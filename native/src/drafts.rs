//! Drafts: the pages of a chapter that is not saved yet, in their own folder.
//!
//! A page gets a short name when it enters (`0`, `1`, ...), in the order it
//! arrives; the user's order only exists in the app until the draft is saved.
//! Pages are made ready when they enter, so saving only moves files.

use std::cmp::Ordering;
use std::fs::{self, File};
use std::io::{self, Read, Write};
use std::path::Path;

use crate::images::{is_ready, shrink_image};
use crate::library::{MangaLibrary, Result, check, remove_dir};
use crate::zip_import::each_page;

/// Long side of a page, in pixels. Only the larger ones are made smaller.
const PAGE_SIDE: u32 = 3000;
const PAGE_QUALITY: u8 = 90;

#[uniffi::export]
impl MangaLibrary {
    /// Fills a draft with the pictures of a CBZ/ZIP file and gives its pages
    /// by name. Empty if there are none.
    pub fn draft_from_zip(&self, draft: String, source_path: String) -> Result<Vec<String>> {
        let dir = self.draft_dir(&draft)?;
        fs::create_dir_all(&dir)?;
        let mut pages = Vec::new();
        each_page(Path::new(&source_path), |source| {
            let page = pages.len().to_string();
            self.add_page(&dir.join(&page), source)?;
            pages.push(page);
            Ok(())
        })?;
        Ok(pages)
    }

    /// Adds a picture at the end of a draft and gives its page.
    pub fn draft_add_image(&self, draft: String, source_path: String) -> Result<String> {
        let dir = self.draft_dir(&draft)?;
        fs::create_dir_all(&dir)?;
        let page = fs::read_dir(&dir)?.count().to_string();
        self.add_page(&dir.join(&page), &mut File::open(source_path)?)?;
        Ok(page)
    }

    /// Where a page of a draft is. None if it does not exist.
    pub fn draft_page_path(&self, draft: String, page: String) -> Result<Option<String>> {
        let path = self.draft_dir(&draft)?.join(check(&page)?);
        Ok(path.is_file().then(|| path.to_string_lossy().into_owned()))
    }

    /// Moves the pages in `order` to the library files, deletes the rest of
    /// the draft and gives the ids of the files. If it fails, the draft stays.
    pub fn save_draft(&self, draft: String, chapter_id: String, order: Vec<String>) -> Result<Vec<String>> {
        let dir = self.draft_dir(&draft)?;
        let mut moves = Vec::new();
        for (i, page) in order.iter().enumerate() {
            let id = format!("page-{chapter_id}-{i}");
            moves.push((dir.join(check(page)?), self.file(&id)?, id));
        }
        for (done, (from, to, _)) in moves.iter().enumerate() {
            if let Err(e) = fs::rename(from, to) {
                for (from, to, _) in &moves[..done] {
                    let _ = fs::rename(to, from);
                }
                return Err(e.into());
            }
        }
        // What is left only takes space until the library is opened again.
        let _ = remove_dir(&dir);
        Ok(moves.into_iter().map(|(_, _, id)| id).collect())
    }

    /// Discarding a draft that does not exist is not an error.
    pub fn discard_draft(&self, draft: String) -> Result<()> {
        remove_dir(&self.draft_dir(&draft)?)
    }
}

impl MangaLibrary {
    /// Copies a page as it is, unless it is too large or stored turned.
    fn add_page(&self, path: &Path, source: &mut dyn Read) -> Result<()> {
        self.write(path, |file| io::copy(source, file).map(|_| ()))?;
        if !is_ready(path, PAGE_SIDE)? {
            let jpeg = shrink_image(path.to_string_lossy().into_owned(), PAGE_SIDE, PAGE_QUALITY)?;
            self.write(path, |file| file.write_all(&jpeg))?;
        }
        Ok(())
    }
}

/// The positions of the names once sorted the way people expect: page2
/// before page10.
#[uniffi::export]
pub fn natural_order(names: Vec<String>) -> Vec<u32> {
    let mut order: Vec<u32> = (0..names.len() as u32).collect();
    order.sort_by_cached_key(|&i| natural_key(&names[i as usize]));
    order
}

/// Sorts numbers inside a name as numbers and ignores upper and lower case.
#[derive(PartialEq, Eq, PartialOrd, Ord)]
pub(crate) struct NaturalKey(Vec<Part>, String);

#[derive(PartialEq, Eq)]
enum Part {
    /// Its digits without the zeros in front, so any length works.
    Number(String),
    Char(char),
}

impl Ord for Part {
    fn cmp(&self, other: &Self) -> Ordering {
        match (self, other) {
            (Self::Number(a), Self::Number(b)) => a.len().cmp(&b.len()).then_with(|| a.cmp(b)),
            (Self::Char(a), Self::Char(b)) => a.cmp(b),
            // A number goes where its digits would.
            (Self::Number(_), Self::Char(b)) => '0'.cmp(b),
            (Self::Char(a), Self::Number(_)) => a.cmp(&'0'),
        }
    }
}

impl PartialOrd for Part {
    fn partial_cmp(&self, other: &Self) -> Option<Ordering> {
        Some(self.cmp(other))
    }
}

pub(crate) fn natural_key(name: &str) -> NaturalKey {
    let mut parts = Vec::new();
    let mut digits = String::new();
    for c in name.to_lowercase().chars() {
        if c.is_ascii_digit() {
            digits.push(c);
            continue;
        }
        if !digits.is_empty() {
            parts.push(number(&digits));
            digits.clear();
        }
        parts.push(Part::Char(c));
    }
    if !digits.is_empty() {
        parts.push(number(&digits));
    }
    NaturalKey(parts, name.to_string())
}

fn number(digits: &str) -> Part {
    Part::Number(digits.trim_start_matches('0').to_string())
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::LibraryError;
    use crate::images::tests::{encoded, halves, with_orientation};
    use crate::library::tests::{Temp, open, s};
    use crate::zip_import::tests::zip_of;
    use image::ImageFormat;
    use zip::CompressionMethod::{Deflated, Stored};

    /// A small picture that differs by its width.
    fn png(width: u32) -> Vec<u8> {
        encoded(&halves(width, 8), ImageFormat::Png)
    }

    impl Temp {
        fn source(&self, bytes: &[u8]) -> String {
            let path = self.dir.join("source");
            fs::write(&path, bytes).unwrap();
            path.to_str().unwrap().to_string()
        }

        fn draft(&self, pictures: &[&[u8]]) -> Vec<String> {
            pictures.iter().map(|p| self.library.draft_add_image(s("d"), self.source(p)).unwrap()).collect()
        }

        fn page(&self, page: &str) -> Vec<u8> {
            fs::read(self.library.draft_page_path(s("d"), s(page)).unwrap().unwrap()).unwrap()
        }
    }

    #[test]
    fn names_sort_the_way_people_expect() {
        let sorted = |names: &[&str]| {
            let order = natural_order(names.iter().map(|n| s(n)).collect());
            order.into_iter().map(|i| names[i as usize].to_string()).collect::<Vec<_>>()
        };
        let pages = ["page10.jpg", "page2.jpg", "Page11.jpg", "page1.jpg", "page3.jpg"];
        assert_eq!(sorted(&pages), ["page1.jpg", "page2.jpg", "page3.jpg", "page10.jpg", "Page11.jpg"]);
        assert_eq!(sorted(&["2/1.jpg", "10/1.jpg", "1/2.jpg", "1/10.jpg"]), ["1/2.jpg", "1/10.jpg", "2/1.jpg", "10/1.jpg"]);
        let long = ["99999999999999999999999999.jpg", "100000000000000000000000000.jpg", "007.jpg", "cover.jpg", ""];
        assert_eq!(sorted(&long), ["", "007.jpg", "99999999999999999999999999.jpg", "100000000000000000000000000.jpg", "cover.jpg"]);
    }

    #[test]
    fn zip_pages_come_out_by_name() {
        let t = Temp::new("zip");
        let (a, b, c) = (png(10), png(20), png(30));
        let zip = zip_of(&[
            ("ch/", b"", Stored),
            ("ch/page10.png", &c, Deflated),
            ("ch/page2.png", &b, Stored),
            ("ch/page1.png", &a, Deflated),
            ("ch/._page1.png", b"x", Stored),
            ("__MACOSX/ch/page1.png", b"x", Stored),
            ("ch/info.xml", b"<a/>", Deflated),
        ]);
        let pages = t.library.draft_from_zip(s("d"), t.source(&zip)).unwrap();
        assert_eq!(pages.iter().map(|p| t.page(p)).collect::<Vec<_>>(), [a, b, c]);
    }

    #[test]
    fn zip_without_pictures_is_empty_and_others_fail() {
        let t = Temp::new("not_zip");
        let empty = zip_of(&[("readme.txt", b"hi", Stored)]);
        assert!(t.library.draft_from_zip(s("d"), t.source(&empty)).unwrap().is_empty());
        for bytes in [&b"not a zip"[..], b""] {
            let result = t.library.draft_from_zip(s("d"), t.source(bytes));
            assert!(matches!(result, Err(LibraryError::InvalidZip { .. })), "{result:?}");
        }
        let fake = zip_of(&[("1.jpg", b"not a picture", Stored)]);
        let result = t.library.draft_from_zip(s("d"), t.source(&fake));
        assert!(matches!(result, Err(LibraryError::InvalidImage { .. })), "{result:?}");
    }

    #[test]
    fn only_large_or_turned_pages_change() {
        let t = Temp::new("sizes");
        let small = encoded(&halves(64, 32), ImageFormat::Jpeg);
        let turned = with_orientation(&small, 6);
        let pages = t.draft(&[&small, &encoded(&halves(3200, 1600), ImageFormat::Png), &turned]);
        let size = |page: &str| {
            let picture = image::load_from_memory(&t.page(page)).unwrap();
            (picture.width(), picture.height())
        };
        assert_eq!(t.page(&pages[0]), small);
        assert_eq!(size(&pages[1]), (3000, 1500));
        assert_eq!(size(&pages[2]), (32, 64));
    }

    #[test]
    fn saving_moves_the_chosen_pages_in_order() {
        let t = Temp::new("save");
        let (a, b, c) = (png(10), png(20), png(30));
        let pages = t.draft(&[&a, &b, &c]);
        let order = vec![pages[2].clone(), pages[0].clone()];
        let ids = t.library.save_draft(s("d"), s("ch"), order).unwrap();
        assert_eq!(ids, ["page-ch-0", "page-ch-1"]);
        let saved = |id: &str| fs::read(t.library.file_path(s(id)).unwrap().unwrap()).unwrap();
        assert_eq!([saved(&ids[0]), saved(&ids[1])], [c, a]);
        assert!(!t.dir.join("drafts/d").exists());
    }

    #[test]
    fn a_failed_save_keeps_the_draft() {
        let t = Temp::new("save_fails");
        let a = png(10);
        let pages = t.draft(&[&a]);
        assert!(t.library.save_draft(s("d"), s("ch"), vec![pages[0].clone(), s("9")]).is_err());
        assert_eq!(t.page(&pages[0]), a);
        assert_eq!(t.library.file_path(s("page-ch-0")).unwrap(), None);
    }

    #[test]
    fn discarding_and_opening_leave_nothing() {
        let t = Temp::new("discard");
        t.draft(&[&png(10)]);
        t.library.discard_draft(s("d")).unwrap();
        t.library.discard_draft(s("d")).unwrap();
        assert_eq!(t.library.draft_page_path(s("d"), s("0")).unwrap(), None);
        t.draft(&[&png(10)]);
        fs::remove_file(t.dir.join("source")).unwrap();
        assert_eq!(open(&t.dir).size().unwrap(), 0);
        assert!(t.library.discard_draft(s("../files")).is_err());
        assert!(t.library.draft_page_path(s("d"), s("../x")).is_err());
    }
}
