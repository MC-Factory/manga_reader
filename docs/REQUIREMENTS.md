# Requirements · Manga Reader

Source of truth for the project's progress. Updated in the same commit that implements each requirement.

## How we work

1. **Plan:** the requirement is written here (what, criteria, files, verification).
2. **Approval:** nothing is implemented without the "ok".
3. **Implementation:** only what belongs to that requirement.
4. **Verification:** `dart run tool/check_rules.dart`, `flutter analyze`, `flutter test` and a check in the app.
5. **Commit:** one per requirement, with its number in the message (`R1: isolated Rust bridge`). Checkboxes and status are updated.

**Statuses:** ⚪ Pending · 🟡 Plan approved · 🔵 In progress · 🟢 Done

**Permanent rule:** no layers. Each requirement adds blocks, screens or an isolated module; blocks only depend on `lib/base/`.

## Summary

| # | Requirement | Status |
|---|---|---|
| R0 | Base: style, blocks, Library, Settings | 🟢 Done |
| R1 | Isolated Rust bridge | ⚪ Pending (plan ready) |
| R2 | Local storage in Rust | ⚪ Pending |
| R3 | Create and edit manga | ⚪ Pending |
| R4 | Manga view and chapter list | ⚪ Pending |
| R5 | Create chapter from images or folder | ⚪ Pending |
| R6 | Reader | ⚪ Pending |
| R7 | Import PDF | ⚪ Pending |
| R8 | Images to PDF | ⚪ Pending |
| R9 | Edit chapter | ⚪ Pending |
| R10 | Home: continue reading and recents | ⚪ Pending |

---

## R0 · Base
**Status:** 🟢 Done · **Commit:** `c741c72`

**What:** flat style (light/dark + accent color), independent blocks, working Library and Settings, component catalog, verifiable rules.

**Acceptance criteria**
- [x] Single style in `lib/base/style.dart`
- [x] 17 blocks in `lib/blocks/`, each one independent
- [x] Library with search, filters and covers
- [x] Settings: theme (System/Light/Dark) and accent color, live
- [x] Component catalog
- [x] `tool/check_rules.dart` checks independence and absence of packages
- [x] Verified on a machine with Flutter (`analyze`, `test`, `run`)

---

## R1 · Isolated Rust bridge
**Status:** ⚪ Pending (plan ready for approval) · **Commit:** —

**What:** add Rust with flutter_rust_bridge, enclosed in `native/` (Rust) and `lib/native/` (what Flutter sees). A single function, `engineVersion()`, to check that it works.

**Acceptance criteria**
- [ ] `flutter run` builds Rust and Flutter with no extra manual steps
- [ ] Settings › Information shows "Engine: Rust x.y.z"
- [ ] No block nor `lib/base/` imports `lib/native/` (new rule in `check_rules`)
- [ ] Without Rust available (web), the app works and shows "Engine: not available"
- [ ] flutter_rust_bridge listed as the first approved package in `README.md`

**Files:** `pubspec.yaml`, `native/` (new), `lib/native/engine.dart` (new), `lib/screens/settings_screen.dart`, `tool/check_rules.dart`, `README.md`

**Required on the machine:** Rust (`winget install Rustlang.Rustup`)

**Verification:** existing tests + a new test for the case without Rust.

---

## R2 · Local storage in Rust
**Status:** ⚪ Pending

**What:** Rust stores mangas, chapters and preferences on the device.

**Visible result:** the theme and accent color are kept after restarting the app.

---

## R3 · Create and edit manga
**Status:** ⚪ Pending

**What:** Create tab with two options: *Create manga* (name and cover) and *Edit manga*.

**Visible result:** the manga appears in the Library and persists.

---

## R4 · Manga view and chapter list
**Status:** ⚪ Pending

**What:** open a manga, see its chapters (read, current), a *Create chapter* button and access to *Edit manga*.

---

## R5 · Create chapter from images or folder
**Status:** ⚪ Pending

**What:** choose images or a folder, order pages (start, end, move, remove, reverse, by name), chapter number and title.

---

## R6 · Reader
**Status:** ⚪ Pending

**What:** full-screen page, one tap shows or hides controls, Manga, Western and Scroll modes, gestures to change page and chapter, hidden scroll bar.

---

## R7 · Import PDF
**Status:** ⚪ Pending

**What:** Rust extracts the pages of a PDF as images to create the chapter with real content.

---

## R8 · Images to PDF
**Status:** ⚪ Pending

**What:** Rust generates a chapter's PDF file from its images.

---

## R9 · Edit chapter
**Status:** ⚪ Pending

**What:** add pages (PDF, images, folder), reorder, remove and change the number or title of an existing chapter.

---

## R10 · Home
**Status:** ⚪ Pending

**What:** continue reading (with saved page) and recents, with persistent progress.
