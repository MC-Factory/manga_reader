//! Pictures the user picks: turned right side up and made smaller.

use std::fs::File;
use std::io::BufReader;
use std::path::Path;

use image::codecs::jpeg::JpegEncoder;
use image::imageops::FilterType;
use image::metadata::Orientation;
use image::{DynamicImage, ImageDecoder, ImageError, ImageReader, Rgb, RgbImage};

use crate::LibraryError;

/// Most memory one decoded picture may take. A 200 MP photo needs 600 MB.
const MAX_DECODED: u64 = 1 << 30;

impl From<ImageError> for LibraryError {
    fn from(e: ImageError) -> Self {
        match e {
            ImageError::IoError(e) if e.kind() != std::io::ErrorKind::UnexpectedEof => e.into(),
            e => Self::InvalidImage { reason: e.to_string() },
        }
    }
}

/// Reads a JPEG, PNG, WebP or GIF (its first frame) and gives it back as a
/// JPEG, right side up, with its long side at most `max_side` pixels. A small
/// picture keeps its size. `quality` goes from 1 to 100.
#[uniffi::export]
pub fn shrink_image(source_path: String, max_side: u32, quality: u8) -> Result<Vec<u8>, LibraryError> {
    let mut decoder = decoder(Path::new(&source_path))?;
    if decoder.total_bytes() > MAX_DECODED {
        return Err(LibraryError::InvalidImage { reason: "too large".to_string() });
    }
    let orientation = decoder.orientation()?;
    let mut picture = DynamicImage::from_decoder(decoder)?;
    if picture.width().max(picture.height()) > max_side {
        // Triangle averages every pixel it drops, so lines stay clean.
        picture = picture.resize(max_side, max_side, FilterType::Triangle);
    }
    // After shrinking, because turning copies every pixel.
    picture.apply_orientation(orientation);

    let mut jpeg = Vec::new();
    JpegEncoder::new_with_quality(&mut jpeg, quality).encode_image(&on_white(picture))?;
    Ok(jpeg)
}

/// True if the picture can be shown as it is: its long side is at most
/// `max_side` and it is not stored turned. Only reads its header.
pub(crate) fn is_ready(path: &Path, max_side: u32) -> Result<bool, LibraryError> {
    let mut decoder = decoder(path)?;
    let (width, height) = decoder.dimensions();
    Ok(width.max(height) <= max_side && decoder.orientation()? == Orientation::NoTransforms)
}

/// The format comes from the content, not from the name.
fn decoder(path: &Path) -> Result<impl ImageDecoder, LibraryError> {
    let reader = ImageReader::new(BufReader::new(File::open(path)?)).with_guessed_format()?;
    Ok(reader.into_decoder()?)
}

/// JPEG has no transparency: what was transparent becomes white.
fn on_white(picture: DynamicImage) -> RgbImage {
    if !picture.color().has_alpha() {
        return picture.into_rgb8();
    }
    let source = picture.into_rgba8();
    RgbImage::from_fn(source.width(), source.height(), |x, y| {
        let [r, g, b, a] = source.get_pixel(x, y).0;
        let mix = |c: u8| ((c as u32 * a as u32 + 255 * (255 - a as u32)) / 255) as u8;
        Rgb([mix(r), mix(g), mix(b)])
    })
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;
    use image::{ImageFormat, Rgba, RgbaImage};
    use std::fs;
    use std::path::PathBuf;

    const RED: Rgb<u8> = Rgb([255, 0, 0]);
    const BLUE: Rgb<u8> = Rgb([0, 0, 255]);

    /// A file in the temporary folder, deleted at the end.
    struct Temp(PathBuf);

    impl Temp {
        fn new(name: &str, bytes: &[u8]) -> Self {
            let path = std::env::temp_dir().join(format!("manga_engine_{}_{name}", std::process::id()));
            fs::write(&path, bytes).unwrap();
            Self(path)
        }

        fn shrink(&self, max_side: u32) -> Result<Vec<u8>, LibraryError> {
            shrink_image(self.0.to_str().unwrap().to_string(), max_side, 90)
        }
    }

    impl Drop for Temp {
        fn drop(&mut self) {
            let _ = fs::remove_file(&self.0);
        }
    }

    /// The left half red and the right half blue.
    pub(crate) fn halves(width: u32, height: u32) -> DynamicImage {
        RgbImage::from_fn(width, height, |x, _| if x < width / 2 { RED } else { BLUE }).into()
    }

    pub(crate) fn encoded(picture: &DynamicImage, format: ImageFormat) -> Vec<u8> {
        let mut bytes = std::io::Cursor::new(Vec::new());
        picture.write_to(&mut bytes, format).unwrap();
        bytes.into_inner()
    }

    /// Puts an EXIF block that only has the orientation into a JPEG.
    pub(crate) fn with_orientation(jpeg: &[u8], orientation: u8) -> Vec<u8> {
        let mut exif = b"Exif\0\0MM\0\x2a\0\0\0\x08\0\x01".to_vec();
        exif.extend([0x01, 0x12, 0, 3, 0, 0, 0, 1, 0, orientation, 0, 0]);
        exif.extend([0; 4]);
        let mut bytes = jpeg[..2].to_vec();
        bytes.extend([0xFF, 0xE1]);
        bytes.extend((exif.len() as u16 + 2).to_be_bytes());
        bytes.extend(exif);
        bytes.extend(&jpeg[2..]);
        bytes
    }

    fn open(jpeg: &[u8]) -> RgbImage {
        image::load_from_memory_with_format(jpeg, ImageFormat::Jpeg).unwrap().into_rgb8()
    }

    fn close(a: &Rgb<u8>, b: Rgb<u8>) -> bool {
        a.0.iter().zip(b.0).all(|(a, b)| a.abs_diff(b) < 20)
    }

    #[test]
    fn shrinks_to_the_limit_and_keeps_the_shape() {
        let wide = Temp::new("wide", &encoded(&halves(2400, 1600), ImageFormat::Jpeg));
        assert_eq!(open(&wide.shrink(1200).unwrap()).dimensions(), (1200, 800));
        let tall = Temp::new("tall", &encoded(&halves(1000, 3000), ImageFormat::Png));
        assert_eq!(open(&tall.shrink(1200).unwrap()).dimensions(), (400, 1200));
    }

    #[test]
    fn a_small_picture_keeps_its_size() {
        let small = Temp::new("small", &encoded(&halves(300, 200), ImageFormat::Jpeg));
        assert_eq!(open(&small.shrink(1200).unwrap()).dimensions(), (300, 200));
    }

    #[test]
    fn turns_a_portrait_photo_right_side_up() {
        // Orientation 6: the left side of the stored pixels is the top.
        let jpeg = with_orientation(&encoded(&halves(1600, 1200), ImageFormat::Jpeg), 6);
        let result = open(&Temp::new("exif", &jpeg).shrink(800).unwrap());
        assert_eq!(result.dimensions(), (600, 800));
        assert!(close(result.get_pixel(300, 100), RED));
        assert!(close(result.get_pixel(300, 700), BLUE));
    }

    #[test]
    fn reads_every_accepted_format() {
        for format in [ImageFormat::Jpeg, ImageFormat::Png, ImageFormat::WebP, ImageFormat::Gif] {
            // GIF is written from RGBA.
            let picture = DynamicImage::from(halves(64, 32).into_rgba8());
            let picture = if format == ImageFormat::Jpeg { halves(64, 32) } else { picture };
            let file = Temp::new(&format!("{format:?}"), &encoded(&picture, format));
            let result = open(&file.shrink(1200).unwrap());
            assert_eq!(result.dimensions(), (64, 32), "{format:?}");
            assert!(close(result.get_pixel(8, 16), RED), "{format:?}");
        }
    }

    #[test]
    fn transparent_becomes_white() {
        let clear = RgbaImage::from_pixel(32, 32, Rgba([0, 0, 0, 0]));
        let file = Temp::new("clear", &encoded(&clear.into(), ImageFormat::Png));
        assert!(close(open(&file.shrink(1200).unwrap()).get_pixel(16, 16), Rgb([255, 255, 255])));
    }

    #[test]
    fn refuses_what_is_not_an_image() {
        let jpeg = encoded(&halves(64, 32), ImageFormat::Jpeg);
        for (name, bytes) in [("text", &b"not an image"[..]), ("empty", b""), ("header", &jpeg[..20])] {
            let result = Temp::new(name, bytes).shrink(1200);
            assert!(matches!(result, Err(LibraryError::InvalidImage { .. })), "{name}: {result:?}");
        }
        let missing = shrink_image("does/not/exist".to_string(), 1200, 85);
        assert!(matches!(missing, Err(LibraryError::Storage { .. })));
    }
}
