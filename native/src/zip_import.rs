//! Reads the pages of a CBZ/ZIP file.

use std::fs::File;
use std::io::{BufReader, Read};
use std::path::Path;

use zip::ZipArchive;
use zip::result::ZipError;

use crate::LibraryError;
use crate::drafts::natural_key;
use crate::library::Result;

impl From<ZipError> for LibraryError {
    fn from(e: ZipError) -> Self {
        match e {
            ZipError::Io(e) if e.kind() != std::io::ErrorKind::UnexpectedEof => e.into(),
            e => Self::InvalidZip { reason: e.to_string() },
        }
    }
}

/// Gives every picture of the file to `page`, by name the way people expect.
/// Each one is read as it is used, so a large file never fills the memory.
pub(crate) fn each_page(path: &Path, mut page: impl FnMut(&mut dyn Read) -> Result<()>) -> Result<()> {
    let mut archive = ZipArchive::new(BufReader::new(File::open(path)?))?;
    let mut entries = Vec::new();
    for i in 0..archive.len() {
        if let Some(name) = archive.name_for_index(i).transpose()?
            && is_page(&name)
        {
            entries.push((i, name.into_owned()));
        }
    }
    entries.sort_by_cached_key(|(_, name)| natural_key(name));
    for (i, _) in entries {
        page(&mut archive.by_index(i)?)?;
    }
    Ok(())
}

/// A picture by its extension, not hidden nor inside a hidden folder or the
/// `__MACOSX` one. The name is never used as a path.
fn is_page(name: &str) -> bool {
    let hidden = |part: &str| part.starts_with('.') || part == "__MACOSX";
    let name = name.replace('\\', "/");
    let Some((_, extension)) = name.rsplit_once('.') else { return false };
    let extension = extension.to_ascii_lowercase();
    !name.split('/').any(hidden) && ["jpg", "jpeg", "png", "webp", "gif"].contains(&extension.as_str())
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;
    use std::io::{Cursor, Write};
    use zip::write::SimpleFileOptions;
    use zip::{CompressionMethod, ZipWriter};

    /// A ZIP with these entries; a name that ends in `/` is a folder.
    pub(crate) fn zip_of(entries: &[(&str, &[u8], CompressionMethod)]) -> Vec<u8> {
        let mut zip = ZipWriter::new(Cursor::new(Vec::new()));
        for (name, bytes, method) in entries {
            let options = SimpleFileOptions::default().compression_method(*method);
            if name.ends_with('/') {
                zip.add_directory(*name, options).unwrap();
            } else {
                zip.start_file(*name, options).unwrap();
                zip.write_all(bytes).unwrap();
            }
        }
        zip.finish().unwrap().into_inner()
    }

    #[test]
    fn only_visible_pictures_are_pages() {
        for name in ["1.jpg", "a/2.JPEG", "a.b/3.png", "4.webp", "5.gif", "a\\6.jpg"] {
            assert!(is_page(name), "{name}");
        }
        for name in ["a/", "a.jpg/", "jpg", "info.xml", "__MACOSX/1.jpg", "a/._1.jpg", ".b/1.jpg", "a\\.1.jpg"] {
            assert!(!is_page(name), "{name}");
        }
    }
}
