//! Engine of Manga Reader. Everything marked `#[uniffi::export]` can be
//! called from Kotlin, through `native/Engine.kt` only.

mod drafts;
mod images;
mod library;
mod zip_import;

pub use drafts::*;
pub use images::*;
pub use library::*;

uniffi::setup_scaffolding!();

/// Version of this crate.
#[uniffi::export]
pub fn engine_version() -> String {
    env!("CARGO_PKG_VERSION").to_string()
}

#[cfg(test)]
mod tests {
    #[test]
    fn version_is_the_crate_version() {
        assert_eq!(super::engine_version(), "0.1.0");
    }
}
