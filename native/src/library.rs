//! The library folder: everything the app keeps on the phone.
//!
//! ```text
//! records/<kind>/<id>.json   small JSON texts (mangas, chapters)
//! files/<id>                 covers and pages
//! drafts/<id>/<page>         pages of a chapter that is not saved yet
//! ```
//!
//! The engine does not read the JSON; it only keeps it. Every write goes to a
//! temporary file first and is renamed at the end, so closing the app in the
//! middle never leaves half a file under its final name.

use std::fs::{self, File};
use std::io::{self, ErrorKind, Write};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, Ordering};

/// Temporary files start with a dot; ids cannot, so they never mix.
const TEMP_PREFIX: &str = ".tmp-";

#[derive(Debug, uniffi::Error)]
pub enum LibraryError {
    /// The id or kind has characters that are not allowed.
    InvalidId { id: String },
    /// The phone could not read or write.
    Storage { reason: String },
    /// The file is not a picture the engine can read.
    InvalidImage { reason: String },
    /// The file is not a CBZ/ZIP the engine can read.
    InvalidZip { reason: String },
}

impl std::fmt::Display for LibraryError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            Self::InvalidId { id } => write!(f, "invalid id: {id:?}"),
            Self::Storage { reason } => write!(f, "storage: {reason}"),
            Self::InvalidImage { reason } => write!(f, "invalid image: {reason}"),
            Self::InvalidZip { reason } => write!(f, "invalid zip: {reason}"),
        }
    }
}

impl std::error::Error for LibraryError {}

impl From<io::Error> for LibraryError {
    fn from(e: io::Error) -> Self {
        Self::Storage { reason: e.to_string() }
    }
}

pub(crate) type Result<T> = std::result::Result<T, LibraryError>;

#[derive(Debug, PartialEq, uniffi::Record)]
pub struct Record {
    pub id: String,
    pub json: String,
}

/// Not just `Library`: JNA has a class with that name and the bindings clash.
#[derive(Debug, uniffi::Object)]
pub struct MangaLibrary {
    root: PathBuf,
    temp_count: AtomicU64,
}

#[uniffi::export]
impl MangaLibrary {
    /// Opens the folder and creates it if it is missing. Open it only once:
    /// it also clears the temporary files of writes that never finished and
    /// the drafts that were never saved.
    #[uniffi::constructor]
    pub fn open(path: String) -> Result<Self> {
        let root = PathBuf::from(path);
        fs::create_dir_all(root.join("records"))?;
        fs::create_dir_all(root.join("files"))?;
        remove_dir(&root.join("drafts"))?;
        clear_temp(&root)?;
        Ok(Self { root, temp_count: AtomicU64::new(0) })
    }

    /// Saves a record, replacing the one with the same id.
    pub fn put(&self, kind: String, id: String, json: String) -> Result<()> {
        let path = self.record_path(&kind, &id)?;
        fs::create_dir_all(self.kind_dir(&kind)?)?;
        self.write(&path, |file| file.write_all(json.as_bytes()))
    }

    /// None if it does not exist or is broken.
    pub fn get(&self, kind: String, id: String) -> Result<Option<String>> {
        match fs::read(self.record_path(&kind, &id)?) {
            Ok(bytes) => Ok(text(bytes)),
            Err(e) if e.kind() == ErrorKind::NotFound => Ok(None),
            Err(e) => Err(e.into()),
        }
    }

    /// Every record of a kind, ordered by id. The unreadable ones are skipped.
    pub fn list(&self, kind: String) -> Result<Vec<Record>> {
        let entries = match fs::read_dir(self.kind_dir(&kind)?) {
            Ok(entries) => entries,
            Err(e) if e.kind() == ErrorKind::NotFound => return Ok(Vec::new()),
            Err(e) => return Err(e.into()),
        };
        let mut records: Vec<Record> = entries
            .filter_map(|entry| {
                let path = entry.ok()?.path();
                let id = path.file_name()?.to_str()?.strip_suffix(".json")?;
                check(id).ok()?;
                let json = text(fs::read(&path).ok()?)?;
                Some(Record { id: id.to_string(), json })
            })
            .collect();
        records.sort_by(|a, b| a.id.cmp(&b.id));
        Ok(records)
    }

    /// Deleting something that does not exist is not an error.
    pub fn delete(&self, kind: String, id: String) -> Result<()> {
        remove(&self.record_path(&kind, &id)?)
    }

    pub fn put_file(&self, id: String, bytes: Vec<u8>) -> Result<()> {
        self.write(&self.file(&id)?, |file| file.write_all(&bytes))
    }

    /// Copies a file piece by piece, without loading it into memory.
    pub fn copy_file(&self, id: String, source_path: String) -> Result<()> {
        let path = self.file(&id)?;
        let mut source = File::open(source_path)?;
        self.write(&path, |file| io::copy(&mut source, file).map(|_| ()))
    }

    /// Where a file is, to load it straight from disk. None if it does not exist.
    pub fn file_path(&self, id: String) -> Result<Option<String>> {
        let path = self.file(&id)?;
        Ok(path.is_file().then(|| path.to_string_lossy().into_owned()))
    }

    /// Deleting something that does not exist is not an error.
    pub fn delete_file(&self, id: String) -> Result<()> {
        remove(&self.file(&id)?)
    }

    /// Bytes that all the records and files take.
    pub fn size(&self) -> Result<u64> {
        Ok(folder_size(&self.root)?)
    }
}

impl MangaLibrary {
    fn kind_dir(&self, kind: &str) -> Result<PathBuf> {
        Ok(self.root.join("records").join(check(kind)?))
    }

    fn record_path(&self, kind: &str, id: &str) -> Result<PathBuf> {
        Ok(self.kind_dir(kind)?.join(format!("{}.json", check(id)?)))
    }

    pub(crate) fn file(&self, id: &str) -> Result<PathBuf> {
        Ok(self.root.join("files").join(check(id)?))
    }

    pub(crate) fn draft_dir(&self, draft: &str) -> Result<PathBuf> {
        Ok(self.root.join("drafts").join(check(draft)?))
    }

    /// Fills a temporary file in the same folder and renames it to `path`.
    pub(crate) fn write(&self, path: &Path, fill: impl FnOnce(&mut File) -> io::Result<()>) -> Result<()> {
        let count = self.temp_count.fetch_add(1, Ordering::Relaxed);
        let temp = path.with_file_name(format!("{TEMP_PREFIX}{count}"));
        let result = File::create(&temp)
            .and_then(|mut file| {
                fill(&mut file)?;
                file.sync_all()
            })
            .and_then(|()| fs::rename(&temp, path));
        if result.is_err() {
            let _ = fs::remove_file(&temp);
        }
        Ok(result?)
    }
}

/// Ids and kinds become file names: letters, digits, `-`, `_` and `.`, and
/// never a dot first, so they cannot leave the folder.
pub(crate) fn check(id: &str) -> Result<&str> {
    let allowed = |c: char| c.is_ascii_alphanumeric() || matches!(c, '-' | '_' | '.');
    if id.is_empty() || id.len() > 200 || id.starts_with('.') || !id.chars().all(allowed) {
        return Err(LibraryError::InvalidId { id: id.to_string() });
    }
    Ok(id)
}

/// None if the bytes are not text or there is nothing in them.
fn text(bytes: Vec<u8>) -> Option<String> {
    String::from_utf8(bytes).ok().filter(|t| !t.trim().is_empty())
}

fn remove(path: &Path) -> Result<()> {
    match fs::remove_file(path) {
        Err(e) if e.kind() != ErrorKind::NotFound => Err(e.into()),
        _ => Ok(()),
    }
}

/// Deleting a folder that does not exist is not an error.
pub(crate) fn remove_dir(path: &Path) -> Result<()> {
    match fs::remove_dir_all(path) {
        Err(e) if e.kind() != ErrorKind::NotFound => Err(e.into()),
        _ => Ok(()),
    }
}

fn clear_temp(dir: &Path) -> io::Result<()> {
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        if entry.file_type()?.is_dir() {
            clear_temp(&entry.path())?;
        } else if entry.file_name().to_string_lossy().starts_with(TEMP_PREFIX) {
            fs::remove_file(entry.path())?;
        }
    }
    Ok(())
}

fn folder_size(dir: &Path) -> io::Result<u64> {
    let mut total = 0;
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        total += match entry.metadata() {
            Ok(data) if data.is_dir() => folder_size(&entry.path())?,
            Ok(data) => data.len(),
            // Renamed or deleted by another call in the meantime.
            Err(e) if e.kind() == ErrorKind::NotFound => 0,
            Err(e) => return Err(e),
        };
    }
    Ok(total)
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;

    /// A library in its own temporary folder, deleted at the end.
    pub(crate) struct Temp {
        pub(crate) library: MangaLibrary,
        pub(crate) dir: PathBuf,
    }

    impl Temp {
        pub(crate) fn new(name: &str) -> Self {
            let dir = std::env::temp_dir().join(format!("manga_engine_{}_{name}", std::process::id()));
            let _ = fs::remove_dir_all(&dir);
            Self { library: open(&dir), dir }
        }
    }

    impl Drop for Temp {
        fn drop(&mut self) {
            let _ = fs::remove_dir_all(&self.dir);
        }
    }

    pub(crate) fn open(dir: &Path) -> MangaLibrary {
        MangaLibrary::open(dir.to_str().unwrap().to_string()).unwrap()
    }

    pub(crate) fn s(text: &str) -> String {
        text.to_string()
    }

    fn names(dir: PathBuf) -> Vec<String> {
        fs::read_dir(dir).unwrap().map(|e| e.unwrap().file_name().into_string().unwrap()).collect()
    }

    #[test]
    fn record_round_trip() {
        let t = Temp::new("round_trip");
        assert_eq!(t.library.get(s("manga"), s("a")).unwrap(), None);
        t.library.put(s("manga"), s("a"), s(r#"{"title":"Ñandú 漫画"}"#)).unwrap();
        t.library.put(s("manga"), s("a"), s(r#"{"title":"漫画"}"#)).unwrap();
        // Still there after opening the library again.
        assert_eq!(open(&t.dir).get(s("manga"), s("a")).unwrap().unwrap(), r#"{"title":"漫画"}"#);
    }

    #[test]
    fn list_is_by_kind() {
        let t = Temp::new("list");
        t.library.put(s("manga"), s("b"), s("{}")).unwrap();
        t.library.put(s("manga"), s("a"), s("{}")).unwrap();
        t.library.put(s("chapter"), s("c"), s("{}")).unwrap();
        let ids = |kind| t.library.list(s(kind)).unwrap().into_iter().map(|r| r.id).collect::<Vec<_>>();
        assert_eq!(ids("manga"), ["a", "b"]);
        assert_eq!(ids("chapter"), ["c"]);
        assert!(ids("other").is_empty());
    }

    #[test]
    fn delete_removes_only_that_one() {
        let t = Temp::new("delete");
        t.library.put(s("manga"), s("a"), s("{}")).unwrap();
        t.library.put(s("manga"), s("b"), s("{}")).unwrap();
        t.library.delete(s("manga"), s("a")).unwrap();
        t.library.delete(s("manga"), s("a")).unwrap();
        assert_eq!(t.library.list(s("manga")).unwrap(), [Record { id: s("b"), json: s("{}") }]);
    }

    #[test]
    fn broken_records_are_skipped() {
        let t = Temp::new("broken");
        t.library.put(s("manga"), s("good"), s("{}")).unwrap();
        let dir = t.dir.join("records/manga");
        fs::write(dir.join("binary.json"), [0xFF, 0xFE, 0x00]).unwrap();
        fs::write(dir.join("empty.json"), "").unwrap();
        fs::create_dir(dir.join("folder.json")).unwrap();
        fs::write(dir.join("other.txt"), "{}").unwrap();
        assert_eq!(t.library.list(s("manga")).unwrap().len(), 1);
        assert_eq!(t.library.get(s("manga"), s("binary")).unwrap(), None);
        assert_eq!(t.library.get(s("manga"), s("empty")).unwrap(), None);
    }

    #[test]
    fn writes_leave_no_temporary_file() {
        let t = Temp::new("temporary");
        t.library.put(s("manga"), s("a"), s("{}")).unwrap();
        t.library.put(s("manga"), s("a"), s("{}")).unwrap();
        assert_eq!(names(t.dir.join("records/manga")), ["a.json"]);

        // A write that fails keeps the previous content.
        t.library.put_file(s("page"), vec![1, 2, 3]).unwrap();
        let path = t.library.file("page").unwrap();
        let failed = t.library.write(&path, |file| {
            file.write_all(&[9])?;
            Err(io::Error::other("no space"))
        });
        assert!(matches!(failed, Err(LibraryError::Storage { .. })));
        assert_eq!(names(t.dir.join("files")), ["page"]);
        assert_eq!(fs::read(&path).unwrap(), [1, 2, 3]);
    }

    #[test]
    fn open_clears_unfinished_writes() {
        let t = Temp::new("unfinished");
        t.library.put(s("manga"), s("a"), s("{}")).unwrap();
        fs::write(t.dir.join("records/manga/.tmp-0"), "{").unwrap();
        fs::write(t.dir.join("files/.tmp-1"), "half").unwrap();
        let library = open(&t.dir);
        assert_eq!(library.size().unwrap(), 2);
        assert_eq!(library.list(s("manga")).unwrap().len(), 1);
    }

    #[test]
    fn file_copy_path_and_delete() {
        let t = Temp::new("files");
        let source = t.dir.join("source.cbz");
        let bytes: Vec<u8> = (0..300_000u32).map(|n| n as u8).collect();
        fs::write(&source, &bytes).unwrap();
        t.library.copy_file(s("pages.cbz"), source.to_str().unwrap().to_string()).unwrap();
        let path = t.library.file_path(s("pages.cbz")).unwrap().unwrap();
        assert_eq!(fs::read(path).unwrap(), bytes);
        assert!(source.exists());

        t.library.delete_file(s("pages.cbz")).unwrap();
        t.library.delete_file(s("pages.cbz")).unwrap();
        assert_eq!(t.library.file_path(s("pages.cbz")).unwrap(), None);

        assert!(t.library.copy_file(s("x"), s("does/not/exist")).is_err());
        assert!(names(t.dir.join("files")).is_empty());
    }

    #[test]
    fn size_adds_records_and_files() {
        let t = Temp::new("size");
        assert_eq!(t.library.size().unwrap(), 0);
        t.library.put(s("manga"), s("a"), s("{}")).unwrap();
        t.library.put_file(s("cover"), vec![0; 1000]).unwrap();
        assert_eq!(t.library.size().unwrap(), 1002);
    }

    #[test]
    fn ids_cannot_leave_the_folder() {
        let t = Temp::new("ids");
        for id in ["", ".", "..", "../x", "a/b", "a\\b", "/x", "C:x", ".tmp-0", "a\0", "ñ"] {
            let invalid = |r: Result<()>| matches!(r, Err(LibraryError::InvalidId { .. }));
            assert!(invalid(t.library.put(s("manga"), s(id), s("{}"))), "{id:?}");
            assert!(invalid(t.library.put(s(id), s("a"), s("{}"))), "{id:?}");
            assert!(invalid(t.library.put_file(s(id), vec![])), "{id:?}");
            assert!(invalid(t.library.delete_file(s(id))), "{id:?}");
            assert!(invalid(t.library.file_path(s(id)).map(|_| ())), "{id:?}");
        }
    }

    #[test]
    fn open_fails_when_the_folder_cannot_be_made() {
        let t = Temp::new("blocked");
        let file = t.dir.join("file");
        fs::write(&file, "").unwrap();
        let path = file.join("library").to_str().unwrap().to_string();
        assert!(matches!(MangaLibrary::open(path), Err(LibraryError::Storage { .. })));
    }
}
