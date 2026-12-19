# Requirements · Manga Reader

Source of truth for the project's progress. Updated in the same commit that implements each requirement.

## How we work

1. **Plan:** the requirement is written here (what, criteria, files, verification).
2. **Approval:** nothing is implemented without the "ok".
3. **Implementation:** only what belongs to that requirement.
4. **Verification:** `cargo test` in `native/`, `gradlew test assembleDebug` and a check on the phone.
5. **Commit:** one per requirement, with its number in the message (`R1: isolated Rust bridge`). Checkboxes and status are updated.

**Statuses:** ⚪ Pending · 🟡 Plan approved · 🔵 In progress · 🟢 Done · ⛔ Replaced

**Permanent rule:** no layers. Each requirement adds blocks, screens or an isolated module; blocks only depend on `ui/base/`.

## Summary

| # | Requirement | Status |
|---|---|---|
| R0 | Base: style, blocks, Library, Settings | 🟢 Done |
| R1 | Isolated Rust bridge | 🟢 Done · replaced by R14 |
| R14 | Installable PWA (web only, no Rust) | ⛔ Replaced by R16 |
| R16 | Android app with a Rust engine (base) | 🔵 In progress (Android Studio and GitHub checks left) |
| R2 | Local storage on the device | 🟢 Done |
| R3 | Create and edit manga | 🟢 Done |
| R4 | Manga view and chapter list | 🟢 Done |
| R5 | Create chapter from images or CBZ/ZIP | 🟢 Done |
| R6 | Reader | 🟢 Done |
| R15 | Storage usage and backup | ⚪ Pending (plan to redo for Android) |
| R10 | Home: continue reading and recents | ⚪ Pending |
| R9 | Edit chapter | ⚪ Pending |
| R13 | Delete mangas and chapters | ⚪ Pending |
| R12 | User lists | ⚪ Pending |
| R8 | Export chapter or manga as CBZ | ⚪ Pending |
| R7 | Import PDF | ⏸ Postponed (can be done in Rust now) |
| R11 | Align existing UI with the design | 🟢 Done |

The table is in the planned order. Since R16 the app is a native Android app (Kotlin, Compose and Rust). R0 to R15 were written for the Flutter version: what they do for the user still holds, but their plans, files and tests refer to that version and are rewritten before each one is redone.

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
**Status:** 🟢 Done · **Commit:** `R1: Isolated Rust bridge`

**What:** add Rust with flutter_rust_bridge, enclosed in `native/` (Rust) and `lib/native/` (what Flutter sees). A single function, `engineVersion()`, to check that it works.

**Acceptance criteria**
- [x] `flutter run` builds Rust and Flutter with no extra manual steps
- [x] Settings › Information shows "Engine: Rust x.y.z"
- [x] No block nor `lib/base/` imports `lib/native/` (new rule in `check_rules`)
- [x] Without Rust available (web), the app works and shows "Engine: not available"
- [x] flutter_rust_bridge listed as the first approved package in `README.md`

**Files:** `pubspec.yaml`, `native/` (new), `lib/native/engine.dart` (new), `lib/screens/settings_screen.dart`, `tool/check_rules.dart`, `README.md`

**Required on the machine:** Rust (`winget install Rustlang.Rustup`)

**Verification:** existing tests + a new test for the case without Rust.

---

## R14 · Installable PWA
**Status:** ⛔ Replaced by R16 · **Commit:** `R14: Installable PWA`

**What:** turn the app into a Progressive Web App that the user installs on the iPhone from Safari and that works offline. Build for web only and remove Rust: it only returned its version, and storage on the web has to use the browser's own APIs anyway. Access to the browser is enclosed in one module, `lib/web/`, the same way `lib/native/` was.

**Acceptance criteria**
- [x] `flutter run -d chrome` and `flutter build web` work with no Rust installed
- [x] `native/`, `lib/native/`, `flutter_rust_bridge.yaml` and the non-web platform folders are gone; `pubspec.yaml` has no external packages
- [ ] Safari on iPhone offers "Add to Home Screen" with the app's name and icon; it opens full screen, without Safari's bars
- [ ] Top and bottom bars respect the notch, the Dynamic Island and the home bar (`viewport-fit=cover`)
- [x] After the first visit, the app opens in airplane mode (checked in Chrome; iPhone pending)
- [x] A new published version replaces the old one on the next launch, without reinstalling (checked in Chrome; iPhone pending)
- [x] Settings › Information shows the app version and "Installed" or "In the browser", instead of the Rust engine
- [x] Only `main.dart` and `app.dart` import `lib/web/`; only `lib/web/` uses `dart:js_interop` (new rules in `check_rules`)
- [x] README explains how to run, build, publish and install on the iPhone; the approved-packages table is empty

**Plan**

| Item | Change | Files |
|---|---|---|
| Remove Rust | Delete the crate, the generated bindings, the bridge config and the `flutter_rust_bridge` and `manga_engine` dependencies. `main.dart` no longer starts an engine | `native/`, `lib/native/`, `flutter_rust_bridge.yaml`, `pubspec.yaml`, `main.dart` |
| Web only | Delete `android/`, `ios/`, `windows/`, `macos/`, `linux/` (generated, unused) | platform folders |
| Browser module | `lib/web/pwa.dart`: is the app installed (`display-mode: standalone`), with a fallback when not on the web so tests run on the VM. Uses `dart:js_interop` from the SDK, no package | `lib/web/` (new) |
| iPhone page | `index.html` with `viewport-fit=cover`, `apple-mobile-web-app-capable`, status bar style, `theme-color` for light and dark, `apple-touch-icon`, title | `web/index.html` |
| Manifest and icons | `display: standalone`, name "Manga Reader", start URL, colors from `Style`; icons 180, 192, 512 and maskable 512, flat book on the accent color | `web/manifest.json`, `web/icons/` |
| Offline | Own service worker (Flutter no longer ships one): precaches every file of the build and serves from cache; the cache name carries the version, so a new version replaces the old one. A build script writes the file list and version into it | `web/sw.js` (new), `tool/build_web.dart` (new) |
| Settings | Information shows "Version 0.1.0" and "Installed / In the browser"; the Rust line goes away | `settings_screen.dart`, `app.dart` |
| Rules | `check_rules` checks the two new rules and drops the `lib/native/` one | `tool/check_rules.dart` |
| Publishing | GitHub Actions workflow that builds with `tool/build_web.dart` and publishes `build/web` to GitHub Pages on every push to `main` | `.github/workflows/deploy.yml` (new) |
| Docs | README (start, structure, rule 7, packages), `docs/DESIGN.md` (devices, prototype vs. real app), this file | `README.md`, `docs/` |

**Tests to update** (`test/widget_test.dart`)
- Settings shows the version and the install state; no Rust line
- Existing R0/R11 tests keep passing unchanged

**Verification:** `check_rules`, `analyze`, `test`; `flutter run -d chrome` on Windows; then on the iPhone: open the published URL in Safari, add to Home Screen, check icon, full screen and safe areas, open it in airplane mode, publish a small change and see it on the next launch.

**Out of scope:** saving data (R2). Until then the Library still shows the sample mangas.

**Notes from the implementation**
- Flutter 3.50 is required: it is the first version that turns `viewport-fit=cover` into `MediaQuery` padding on the web.
- `web/flutter_bootstrap.js` starts Flutter without Flutter's own service worker, which would otherwise replace and unregister ours.
- The build serves CanvasKit from our own files (`--no-web-resources-cdn`), and `sw.js` precaches only the renderer Safari uses (about 10 MB in total). Chrome's variants are cached the first time they are used.

**Decisions**
- Host: GitHub Pages from a public GitHub repository (the code is public; user data never leaves the phone). The repository is created and pushed as part of this requirement.

---

## R16 · Android app with a Rust engine (base)
**Status:** 🔵 In progress, only opening it in Android Studio and the first GitHub build are left · **Commit:** `R16: Android app with a Rust engine (base)`

**What:** replace the Flutter web app with a native Android app in Kotlin and Jetpack Compose, with an engine in Rust. Only the base: project, design tokens, floating tab bar, Settings and one engine function that returns its version.

**Acceptance criteria**
- [x] Flutter is gone
- [ ] The project opens and builds in Android Studio
- [x] `gradlew assembleDebug` compiles Rust, writes the Kotlin bindings and builds the app in one step
- [x] `ui/base` has the same colors, accents, radii, spacing and typography as the Flutter version
- [x] Floating tab bar with Library, Home, Create and Settings: icons only, the active one filled with the accent color
- [x] Settings › Appearance changes between System, Light and Dark live, and the choice is kept after closing the app
- [x] Settings › Information shows "Engine: Rust x.y.z" and the app version
- [x] Looks right on the phone in light and dark
- [x] No external packages except UniFFI and JNA; only `native/Engine.kt` uses the bindings
- [ ] GitHub builds the app on every push and keeps the APK

**Notes from the implementation**
- Library, Home and Create are placeholders. R2 to R6 are redone natively, each with its own plan.
- The accent color is blue for now: the presets and the free color are in `Style.kt`, but the picker in Settings and the component catalog are not ported yet.
- Preferences use Android's `SharedPreferences`.
- `compileSdk` is 37 because current AndroidX libraries require it; `targetSdk` stays at 36. The newest Compose (1.13) asks for SDK 37.1, so the previous stable release is used.
- Checked on a Galaxy SM-S948B with Android 16: Library and Settings in light and dark, and the theme kept after closing the app.
- The app is built only for `arm64-v8a`, so it does not install on an x86 emulator.

---

## R2 · Local storage on the device
**Status:** 🟢 Done · **Commit:** `R2: Local storage on the device (native)`

> The Flutter version (IndexedDB in the browser) is in the git history at `e432921`. This is the native plan.

**What:** the app keeps its data on the phone, in its private folder, through the Rust engine: mangas and chapters as small JSON records, and covers and pages as image files. One folder for everything makes backup (R15) and deleting (R13) simple. Preferences (theme and accent color) stay in Android's `SharedPreferences`. Also ports the accent color picker that R16 left out.

**Visible result:** the theme and the accent color, including a free color, are kept after closing the app. Settings › Information › Storage shows "Only on this device" and how much the library takes.

**Acceptance criteria**
- [x] The engine opens a library folder inside the app's private storage (`filesDir/library`) and creates it if it is missing
- [x] Records by kind (`manga`, `chapter`): put, get, list, delete. Each one is a JSON file written safely (write to a temporary file, then rename), so closing the app in the middle never leaves a broken record
- [x] Files (covers, pages): save from bytes, copy from a picked file without loading it into memory, delete, and give back their path so images load straight from disk
- [x] A broken or unreadable record is skipped, not a crash
- [x] Engine calls run off the main thread, so the screen never freezes
- [x] Settings › Accent color: the five system colors, Monochrome and a free color (saturation/brightness square, hue bar and hex), as in the Flutter version; the choice is kept after closing the app and a free color comes back with the same hex
- [x] Settings › Information › Storage: "Only on this device" and the size of the library ("0 B" when empty)
- [x] If the library cannot be opened, the app still starts and Settings says "Storage not available"

**Plan**

| Item | Change | Files |
|---|---|---|
| Engine | `Library` object exported with UniFFI: `open(path)`, `put/get/list/delete` of records (JSON text, the engine does not read it), `put_file(id, bytes)`, `copy_file(id, source_path)`, `file_path(id)`, `delete_file(id)`, `size()`. Folder layout `records/<kind>/<id>.json` and `files/<id>`; ids are checked so they cannot leave the folder. Errors come back as one `LibraryError` type. Only the Rust standard library, no new crates | `native/src/library.rs` (new), `native/src/lib.rs` |
| Kotlin door | `Engine.kt` opens the library and wraps every call in a coroutine on `Dispatchers.IO`; only `App.kt` and `MainActivity.kt` use it | `native/Engine.kt` |
| Preferences | `AppSettings` keeps theme, accent id and free color hex in `SharedPreferences`; unknown values fall back to the defaults | `App.kt` |
| Blocks (ported) | `SwatchPicker` (row of color circles, the last one opens the free color) and `ColorPicker` (square, hue bar, hex field), each on its own, only Compose + `ui/base` | `ui/blocks/SwatchPicker.kt`, `ColorPicker.kt` (new) |
| Settings | Accent color section; Storage row with the library size | `SettingsScreen.kt` |
| Docs | README (structure, engine), this file | `README.md`, `docs/REQUIREMENTS.md` |

**Tests to add**
- Rust (`cargo test`, also in CI): record round trip, list by kind, delete, broken file skipped, safe write leaves no temporary file, file copy and size, ids like `../x` refused
- Kotlin unit tests (JUnit, the standard Android test library): preferences round trip, broken values give the defaults, free color hex round trip

**Verification:** `cargo test`, `gradlew test assembleDebug`; on the phone: pick an accent color and a free color, close the app from recent apps, open it again: same theme and color; Settings shows the storage row.

**Packages to approve:** JUnit 4 for the Kotlin unit tests (test only, not in the app).

**Notes from the implementation**
- The exported object is called `MangaLibrary`, not `Library`: JNA has a class with that name and the generated bindings did not compile.
- `open` also clears temporary files left by a write that never finished.
- The engine skips records that are empty or not text; `Engine.kt` gives records as `JSONObject` and skips those whose JSON is broken.
- Android gives a picked file as a stream, not as a path, so `Engine.copyFile` first writes it to a temporary file in the app's cache. It is never whole in memory, but for a moment it takes twice its size on disk.
- Nothing in the app creates records or files yet. Those calls were checked on the phone with a throwaway build: records, broken record, files, and a 100 MB copy with less than 1 MB of extra memory.
- Checked on a Galaxy SM-S948B with Android 16: a preset and a free color kept after force-stopping the app, light and dark, and "Storage not available" when the folder cannot be opened.

**Out of scope:** creating mangas and chapters (R3, R5); backup (R15); deleting (R13).

---|---|---|
| Storage API | `Storage` in `lib/web/storage.dart`: `open()`, `readPrefs()` / `writePrefs(Map)`, `put/get/delete/list` of JSON records by kind (`manga`, `chapter`), `putFile/getFile/deleteFile` for page bytes, `persist()`. Browser version on IndexedDB (database `manga_reader`, stores `prefs`, `records`, `files`) through `dart:js_interop`; an in-memory version for tests and the VM | `lib/web/storage.dart`, `storage_browser.dart`, `storage_memory.dart` (new) |
| Preferences | `AppSettings` gets `toJson`/`fromJson` (theme mode, accent id, custom hex). Unknown or broken values fall back to the defaults | `app.dart` |
| Save on change | `app.dart` listens to `AppSettings` and writes the preferences on every change | `app.dart` |
| Start | `main.dart` opens storage, reads the preferences and asks for persistence before `runApp`; errors are logged and ignored | `main.dart` |
| Settings | The Storage row shows whether storage is persistent | `settings_screen.dart`, `app.dart` |
| Docs | README (structure, `lib/web/`), this file | `README.md`, `docs/REQUIREMENTS.md` |

**Tests to add** (`test/widget_test.dart`)
- Changing theme and accent writes them; a new `MangaApp` with the stored preferences shows them
- Custom color round trip; broken stored values give the defaults
- Storage row text with and without persistence

**Verification:** `check_rules`, `analyze`, `test`; in Chrome: change theme and color, F5, they stay; on the iPhone (after publishing): same, closing the app from the app switcher.

**Notes from the implementation**
- The browser version was also checked in Chrome with a throwaway build: records by kind, delete, and files as Blobs round-trip through IndexedDB.
- Headless Chrome does not grant persistent storage, so it shows "May be cleared"; Safari decides on its own, without asking.

**Out of scope:** creating mangas and chapters (R3, R5); the Library keeps showing the sample mangas until R3.

---

## R3 · Create and edit manga
**Status:** 🟢 Done · **Commit:** `R3: Create and edit manga (native)`

> The Flutter version is in the git history at `52d6358`. This is the native plan.

**What:** the Create tab with *Create manga* (name and cover) and *Edit manga* (pick one, change its name or cover), and the real Library with the saved mangas. Mangas and covers are saved through the engine (R2).

**Visible result:** a manga created on the phone, with a photo from the gallery as cover, appears in the Library and is still there after closing the app.

**Acceptance criteria**
- [x] Create home: title "Create", a one-line hint and two cards: *Create manga* ("Name and cover; add chapters afterwards") and *Edit manga* ("Change name or cover")
- [x] Manga form: cover preview 112 × 160 with *Upload image* / *Change image* and *Remove*, and the Name row; the button says *Create manga* or *Save changes* and is disabled while the name is empty, with the reason below
- [x] The cover comes from Android's photo picker (no permission needed). The engine turns it right side up (EXIF orientation) and reduces it to at most 1200 px on its long side, as JPEG, so a 50 MP photo does not fill memory
- [x] A manga without a cover shows a flat placeholder color, always the same for that manga
- [x] Saving returns to Create home with "«Name» created" or "Changes saved"; back (button or Android's back gesture) returns without saving
- [x] Edit manga: list with small cover, name and number of chapters; empty state when there are none
- [x] Library as in the design: search field, filter button (All, Favorites, Reading, To read) and +, two-column grid of cover cards, newest first; "No mangas yet. Tap + to add one." when empty; + opens Create
- [x] Changing or removing a cover deletes the old file
- [x] Everything persists after closing the app; covers load off the main thread and the Library scrolls smoothly

**Plan**

| Item | Change | Files |
|---|---|---|
| Engine | `shrink_image(source_path, max_side, quality) -> bytes`: decodes JPEG, PNG, WebP or GIF, applies the EXIF orientation, resizes and encodes JPEG. Uses the crate `image` (only those formats) | `native/src/images.rs` (new), `Cargo.toml` |
| Model | `Manga` (id, title, cover file id, chapters, current, lists, created, updated) with JSON through `org.json`, broken records skipped; placeholder color from the id; filter lists | `data/Manga.kt` (new) |
| Kotlin door | `Engine.shrinkImage(uri)` copies the picked image to the cache and calls the engine; covers are decoded from their file path with `BitmapFactory`, sampled down to the size shown, off the main thread | `native/Engine.kt` |
| Blocks (ported) | `ActionCard`, `FieldRow`, `CoverImage`, `Notice`, `CoverCard`, `SearchField`, `ChipBar`, `CircleIconButton`, `BlockButton`, `EdgeFade`: each on its own, only Compose + `ui/base`, ported from the Flutter files in history | `ui/blocks/*.kt` |
| Screens | `LibraryScreen`, `CreateScreen`, `MangaListScreen`, `MangaFormScreen`; they compose blocks and report through callbacks | `ui/screens/*.kt` |
| App | Loads mangas and covers at start; the photo picker (`PickVisualMedia`, already in AndroidX Activity); save, cover change and delete through the engine; navigation inside Create (home → list → form) and Android back | `App.kt` |
| Docs | README (blocks, approved crate `image`), this file | `README.md`, `docs/REQUIREMENTS.md` |

**Tests to add**
- Rust: shrink keeps the aspect ratio and the 1200 px limit, rotates an image with EXIF orientation 6, refuses a file that is not an image
- Kotlin: `Manga` JSON round trip, broken records skipped, same placeholder color for the same id, newest-first order and search filter

**Verification:** `cargo test`, `gradlew test assembleDebug`; on the phone: create two mangas (one with a camera photo taken in portrait), edit one, change and remove a cover, close the app, open it again; Library and Create in light and dark.

**Packages to approve:** the Rust crate `image` (decoding and resizing pictures), with only the JPEG, PNG, WebP and GIF formats.

**Notes from the implementation**
- `org.json` is part of Android and does nothing in tests on the computer, so the Kotlin tests check the plain values that go into the JSON and come out of it. The JSON itself was checked on the phone.
- Transparent parts of a picture become white, because JPEG has no transparency. A GIF uses its first frame.
- Pictures in HEIC (an option of some cameras) are not among the approved formats: the form says "This image cannot be used. Try another one.".
- If saving fails, the form stays open and says so, and the new cover file is deleted.
- Covers are read when they are shown, at the size shown, and the latest ones stay in memory, instead of loading all of them at the start.
- Android back inside Create goes one step back; from the first screen of any other tab it goes to the Library, and from the Library it leaves the app.
- `LargeTitle` got a subtitle and `GroupedList` got a picture, subtitle and action per row, as they had in Flutter.
- Turning the phone or changing the system theme no longer restarts the screen (`configChanges` in the manifest), so a picked cover is not lost halfway.
- A card in the Library does nothing when touched until the manga view exists (R4).
- Checked on a Galaxy SM-S948B with Android 16, with a made 50 MP portrait JPEG (EXIF orientation 6) and a PNG, because the phone had no camera photos: create, rename, change and remove a cover, close and reopen, light and dark. With 42 mangas with covers, 90% of the frames took 12 ms or less while scrolling.

**Out of scope:** the manga view and chapters (R4, R5); deleting a manga (R13); user lists (R12); the component catalog screen (later, together with the remaining blocks).

---

## R4 · Manga view and chapter list
**Status:** 🟢 Done · **Commit:** `R4: Manga view and chapter list (native)`

> The Flutter version is in the git history at `59939e1`. This is the native plan.

**What:** each manga gets its own view, as in the prototype: header with cover, title and progress, *Continue*, *Create chapter* and the list of chapters. Chapters are stored through the engine, ready for R5 (creating them) and R6 (reading them).

**Visible result:** tapping a manga in the Library opens its view; with no chapters it says so and invites to create the first one.

**Acceptance criteria**
- [x] The view opens from a Library card, from *Edit manga* ("See chapters and add one") and right after creating a manga
- [x] Header: cover 112 × 160 (or placeholder), title, "N chapters · reading Ch. X" or "No chapters yet"
- [x] *Continue Ch. N* only when there are chapters
- [x] Chapter rows, newest first: "Chapter N" (plus its title), "P pages"; read ones in gray with ✓; the current one with "Reading" in the accent color; a pencil button (44 dp, labelled "Edit chapter N")
- [x] Empty state: "No chapters yet. Tap «Create chapter» to add the first one."
- [x] Back (button or Android's back gesture) returns to where the user came from (Library or Create); *Edit manga* opens the form for this manga and comes back here after saving
- [x] The tab bar stays visible and marks the tab the user came from
- [x] Library cards show "No chapters" or "Ch. N" from the stored chapters
- [x] *Continue*, opening a chapter, editing a chapter and *Create chapter* show "Coming in a later update." until R5, R6 and R9

**Plan**

| Item | Change | Files |
|---|---|---|
| Model | `Chapter` (id, manga id, number, optional title, page file ids, created) with JSON like `Manga`; label "Chapter N · title". A manga keeps `current` and `page`; a chapter is read when its number is lower than `current`. The chapter count comes from the stored chapters | `data/Chapter.kt` (new), `data/Manga.kt` |
| Block (new) | `TagText`: the accent "Reading" label. The rows reuse `GroupedList` (title, subtitle, dimmed, trailing) | `ui/blocks/TagText.kt` (new) |
| Screen (new) | `MangaScreen`: back and edit buttons, header (`CoverImage`, title, caption, `BlockButton` *Continue*), *Create chapter*, list or empty text; reports through callbacks | `ui/screens/MangaScreen.kt` (new) |
| Form | "See chapters and add one" link when editing | `MangaFormScreen.kt` |
| App | Loads chapters at start; keeps which manga is open and the tab it came from; opens the view after creating; Library card tap; Android back; notices for what comes later | `App.kt` |
| Docs | README (blocks), this file | `README.md`, `docs/REQUIREMENTS.md` |

**Tests to add** (Kotlin)
- `Chapter` round trip and broken records skipped; `Manga` keeps `current` and `page`
- Order newest first, read / current / unread state, header caption ("3 chapters · reading Ch. 2", "No chapters yet"), *Continue* target

**Verification:** `cargo test`, `gradlew test assembleDebug`; on the phone, with three test chapters written through the engine: order, ✓, "Reading", *Continue Ch. 2*; open from the Library and from Edit manga; back to the right tab; light and dark. Test data removed afterwards.

**Notes from the implementation**
- `GroupedList` got `dimmed` and `trailing` per row, as it had in Flutter. New icon `ic_check`.
- A chapter record is broken without an id, a manga id or a number; it is skipped and the rest load.
- A new manga opens its view instead of showing "«Name» created" on the Create home (changes R3). Back from there goes to the Create home.
- From *Edit manga*, "See chapters and add one" opens the view and back returns to the list of mangas. The link is not shown when the form was opened from the view itself.
- The Library keeps its search, filter and position while a manga is open and when changing tabs.
- If the user leaves the form while it is saving, the manga is saved but the app stays where the user went.
- With chapters but none started, *Continue* goes to the lowest number. The Library card would say "Ch. 0" then, as in Flutter; it cannot happen until chapters can be created, so R5 decides that text.
- Checked on a Galaxy SM-S948B with Android 16: three chapters written straight into the app's library folder, in mixed order, with the manga on chapter 2. The test data was removed afterwards.

**Out of scope:** creating chapters (R5), the reader (R6), editing chapters (R9), deleting (R13). No new packages.

---

## R5 · Create chapter from images or CBZ/ZIP
**Status:** 🟢 Done · **Commit:** `R5: Create chapter from images or CBZ/ZIP (native)`

> The Flutter version is in the git history at `ebd0710`. This is the native plan.

**What:** from a manga's view, *Create chapter* opens the New chapter screen, as in the prototype: choose the source, set number and title, put the pages in order and save. Rust reads the CBZ/ZIP and stores the pages; nothing big passes through memory.

**Visible result:** a chapter made from gallery images or from a CBZ appears in the manga's list with its page count and stays after closing the app.

**Acceptance criteria**
- [x] Source: two cards, *Images* ("Choose the pages; they are sorted by name", several at once) and *CBZ or ZIP file* ("A chapter packed in one file"); both open Android's file picker
- [x] A CBZ/ZIP is read by the engine: only images (JPG, PNG, WebP, GIF), skipping `__MACOSX`, folders and hidden files, sorted by name the way people expect (page2 before page10); stored and deflated entries both work; a 500 MB CBZ does not fill memory
- [x] After choosing: a summary panel (file name or "N images", page count) with *Change*
- [x] Chapter: *Number* (the next one suggested, numeric keyboard) and *Title* (optional). If the number exists: "Chapter N already exists; saving replaces it."
- [x] Pages: "Pages · N" with *Reverse* and *By name*; numbered thumbnails in three columns with *First* and *Last* tags
- [x] Tapping a page selects it and shows a floating bar: "Page N", move to start, left, right, to end, use as manga cover, remove (44 dp buttons with labels)
- [x] *Save chapter* is disabled without pages or a valid number, with the reason below
- [x] Saving stores the pages and the chapter, replaces a chapter with the same number (deleting its files) and returns to the view with "Chapter N saved"; leaving without saving deletes the draft files
- [x] Pages keep their quality; only images over 3000 px on their long side are reduced. Thumbnails are decoded small, so 200 pages scroll smoothly
- [x] "Use as manga cover" sets the cover (1200 px, as in R3)
- [x] Library card for a manga with chapters not started yet: "Not started" (today it would say "Ch. 0")

**Plan**

| Item | Change | Files |
|---|---|---|
| Engine | `draft_from_zip(path)` and `draft_add_image(path)` put pages in a draft folder (`drafts/<id>/`) and return their names in natural order; `save_draft(draft, chapter_id, order)` moves the chosen pages into `files/page-<chapter>-<i>` (reducing only those over 3000 px); `discard_draft(draft)`. Natural name order in Rust. Crate `zip` with only the deflate feature | `native/src/zip_import.rs`, `drafts.rs` (new), `Cargo.toml` |
| Kotlin door | Picks with `OpenMultipleDocuments` (images, keeps file names) and `OpenDocument` (any type, since Android often does not know `.cbz`); copies from the content URI to the cache in chunks; thumbnails from file paths with `BitmapFactory` sampling, off the main thread | `native/Engine.kt` |
| Blocks | `PageThumb` ported; `FieldRow` gets a numeric keyboard option; the floating bar is a `Surface` with `CircleIconButton`s, composed in the screen | `ui/blocks/PageThumb.kt` (new), `FieldRow.kt` |
| Screen (new) | `ChapterFormScreen`: source, summary, chapter fields, pages grid (lazy, three columns) and selection bar; keeps the order in memory and reports through callbacks | `ui/screens/ChapterFormScreen.kt` (new) |
| App | Opens it from *Create chapter*; runs picking, draft and save; replaces a chapter with the same number; "use as cover"; discards the draft on back; Library "Not started" | `App.kt`, `LibraryScreen.kt` |
| Docs | README (structure, approved crate `zip`), this file | `README.md`, `docs/REQUIREMENTS.md` |

**Tests to add**
- Rust: ZIP with stored and deflated entries, folders, `__MACOSX` and hidden files skipped, natural order, not-a-ZIP error; draft save order, big image reduced and small one untouched, discard leaves nothing
- Kotlin: suggested number, clash text, reorder operations (to start, left, right, to end, reverse, by name), save disabled reasons

**Verification:** `cargo test`, `gradlew test assembleDebug`; on the phone: a chapter from several gallery images and one from a real CBZ (deflated, page1/2/3/10/11), reorder, use a page as cover, save, force-stop and reopen; a chapter with 200 pages scrolls smoothly; test data removed afterwards.

**Packages:** the Rust crate `zip` (reading CBZ/ZIP files), with only the deflate feature.

**Notes from the implementation**
- Pages are made ready when they enter the draft, not when saving: the ones over 3000 px are reduced and the ones stored turned (EXIF) are put upright, both as JPEG at quality 90. The rest are copied byte by byte. Saving only moves files, so it is instant.
- The engine sorts the picked images with `natural_order`; "By name" goes back to that order, so Kotlin does not need its own comparison.
- Replacing a chapter keeps its id: the record changes in one write and then the old pages are deleted.
- The drafts live in `drafts/` in the library folder and are emptied when the library is opened, in case Android closed the app with the form open. The form itself is not kept in that case.
- `FieldRow` with `numeric` selects the number when touched. Without it the cursor landed before the suggested number and typing 1 over a suggested 2 gave 12.
- Android's picker for *Images* only offers JPG, PNG, WebP and GIF. Its Downloads view shows a copied file only after Android has indexed it.
- A very long strip (webtoon) is also reduced to 3000 px on its long side, so it loses width. To review if strips are added.
- Checked on a Galaxy SM-S948B with Android 16: a deflated CBZ (page1/2/3/10/11 plus hidden files), six images with one of 3600 × 5112, reorder, remove, cover, clash and replacement, a file that is not a ZIP, force-stop and reopen, and a 200-page CBZ (95% of the frames under 15 ms while scrolling, debug build). A 500 MB file was not tried; files are copied in pieces. The test data was removed afterwards.

**Out of scope:** reading the chapter (R6), editing a saved chapter (R9), PDF (R7).

---

## R6 · Reader
**Status:** 🟢 Done · **Commit:** `R6: Reader (native)`

> The Flutter version is in the git history at `3b44134`. This is the native plan.

**What:** full-screen page, one tap in the middle shows or hides the controls and one on a side turns the page, Manga, Western and Scroll modes, gestures to change page and chapter, no scroll bars. The app remembers where the user is in each manga.

**Visible result:** tapping a chapter or *Continue Ch. N* opens it full screen; the user reads page by page or scrolling, moves on to the next chapter, and when coming back the manga reopens on the same page.

**Acceptance criteria**
- [x] Opens from a chapter row (page 1, or the saved page if it is the current chapter) and from *Continue Ch. N* (the saved page)
- [x] The page fills the screen (fit inside, black background in both themes); the tab bar is hidden; Android's status and navigation bars hide while reading and come back with a swipe from the edge; the screen does not turn off while reading
- [x] One tap in the middle (anywhere in Scroll) shows or hides the controls with a slide; they are visible when a chapter opens
- [x] Top bar: back (to the manga's view), manga title and "Chapter N"; Android's back gesture does the same
- [x] Bottom bar: arrows, "Page X of Y", progress bar in the accent color and the mode selector (Manga, Western, Scroll); same height in the three modes
- [x] Manga (default): swipe right or the left arrow goes to the next page; progress fills from right to left
- [x] Western: swipe left or the right arrow goes to the next page; progress fills from left to right
- [x] One tap on a side changes page in Manga and Western, like the arrow on that side: in Manga the left third goes to the next page and the right third to the previous one; in Western the other way round. It does not show or hide the controls
- [x] Scroll: pages one below another, scroll down; the counter follows the page in the middle of the screen; no arrows
- [x] Changing chapter: past the last page opens the next chapter and the counter says "Chapter N+1" for a moment; back from page 1 opens the previous one at its last page; in Scroll, pulling again at the edge does it, only if the user was already at the edge when the drag began; at the ends: "Last chapter" / "First chapter"
- [x] The chosen mode is kept for all mangas
- [x] Progress is saved (current chapter and page): earlier chapters show ✓, *Continue* opens the same page after closing the app, and the Library card shows "Ch. N"
- [x] Memory stays low with long chapters: only the visible page and its neighbours are decoded, no larger than the screen

**Plan**

| Item | Change | Files |
|---|---|---|
| Screen (new) | `ReaderScreen`: Compose `HorizontalPager` (reversed in Manga) and `LazyColumn` for Scroll, both from Compose Foundation (no new package); pages decoded from their file paths with `BitmapFactory` sampling to the screen size, off the main thread, keeping only nearby pages; edge pull detection for chapter change. The bars are composed in the screen from `Surface`, `CircleIconButton`, `Segmented` and two ported blocks | `ui/screens/ReaderScreen.kt` (new) |
| Blocks (ported) | `ProgressLine` (fills from either side) and `Hideable` (slide in/out) | `ui/blocks/ProgressLine.kt`, `Hideable.kt` (new) |
| Settings | Reading mode in `SharedPreferences` with theme and accent | `App.kt` |
| App | Opens the reader from the chapter row and *Continue* (no more "Coming in a later update" for those); hides the tab bar and the system bars, keeps the screen on; saves `current` and `page` through the engine shortly after the page changes and when leaving | `App.kt`, `MainActivity.kt` |
| Docs | README, this file | `README.md`, `docs/REQUIREMENTS.md` |

**Tests to add** (Kotlin)
- Arrow direction per mode, progress direction, next and previous page and chapter rules (first/last chapter messages), page kept when switching mode, start page from a row and from *Continue*, mode preference round trip

**Verification:** `gradlew test assembleDebug`; on the phone with *Boruto: Two Blue Vortex* chapter 40 (and a second test chapter to check changing chapter, removed afterwards): the three modes, arrows and swipes, tap to hide, system bars, back gesture, force-stop and *Continue* to the same page, light and dark.

**Notes from the implementation**
- Opening a chapter makes it the current one at once, also when it comes before the one being read: the later chapters stop showing ✓.
- Android's bars: with the behavior that hides them again by itself, Android gave the back gesture to the page, which turned instead of going back. The reader uses the default behavior and hides the bars again after 3 seconds. A swipe from the top opens the notifications directly.
- Scroll reads the size of every page (not the images) before showing the list, so nothing jumps while pages load.
- In Scroll the counter says the last page when the list is at its end, even if that page does not reach the middle of the screen.
- The engine is not changed: `Engine.kt` decodes the pages to the size they have on the screen.
- The place is saved 600 ms after the last page turn, when leaving the reader and when the app goes to the background.
- New tests: 9 for the reader's rules and 1 for the mode preference. That the page is kept when switching mode was checked on the phone, since the unit tests do not draw screens.
- Checked on a Galaxy SM-S948B with Android 16: the three modes with a real 40-page chapter, and changing chapter (arrows, swipes and pulls) with a separate test manga, removed afterwards. Scrolling through the 40 pages took the app from 290 to 376 MB (debug build).

- Tapping the sides was added after the first version, in its own commit (`R6: Turn pages by tapping the sides`). It follows the same path as the arrows, so it also changes chapter; only then do hidden controls come back, to show "Chapter N", "Last chapter" or "First chapter", as with swipes. While a page slides after a tap or an arrow (250 ms) the pager ignores swipes, so quick taps add up. Two more tests cover the zones.

**Out of scope:** pinch to zoom (can be a later requirement), Home's continue reading (R10), editing chapters (R9). No new packages.

---

## R7 · Import PDF
**Status:** ⚪ Pending

**Status:** ⏸ Postponed. Rendering PDF pages on the web needs pdf.js, an external package that would have to be approved and isolated first.

**What:** extract the pages of a PDF as images to create the chapter with real content.

---

## R8 · Export chapter or manga as CBZ
**Status:** ⚪ Pending

**What:** save a chapter, or a whole manga, as a CBZ file (our own ZIP writer) that the user can keep in Files or open in other readers. Replaces "Images to PDF".

---

## R9 · Edit chapter
**Status:** ⚪ Pending

**What:** add pages (images, CBZ/ZIP), reorder, remove and change the number or title of an existing chapter.

**Acceptance criteria**
- [ ] A page can be used as the manga's cover
- [ ] Warns when the chapter number already exists (other than its own)

---

## R15 · Storage usage and backup
**Status:** ⚪ Pending · **Commit:** —

> The plan below was written for the web version (IndexedDB, Blob, `navigator.share`) and was never implemented. The criteria still describe what the user gets; the plan is rewritten for Android (Rust writes the ZIP, the system *Save as* dialog picks where) before R15 starts.

**What:** Settings › Storage shows the space the app uses and what is left (`navigator.storage.estimate()`), and whether storage is persistent. *Export backup* saves everything (mangas, chapters, pages, progress, preferences) to one file that goes to Files or iCloud Drive; *Import backup* restores it.

**Why:** the data lives only in the app; deleting it from the Home Screen or clearing Safari's website data erases it.

**Visible result:** in Settings the user sees "2.4 GB used · 180 GB free", exports a backup to Files, and after deleting the app and installing it again imports that file and gets everything back.

**Acceptance criteria**
- [ ] Settings has a *Storage* section: used space and free space with a bar, how many mangas, chapters and pages, "Only on this device" or "May be cleared", and "Last backup: never / today / N days ago"
- [ ] *Export backup* makes one file, `manga-reader-backup-YYYY-MM-DD.zip`, with everything in the app; on the iPhone it opens the share sheet (*Save to Files*); where sharing files is not possible it downloads the file
- [ ] The backup is a normal ZIP: `backup.json` (format version, preferences, manga and chapter records) and `files/…` (covers and pages, stored as they are, not compressed again)
- [ ] A big library works: pages are never all loaded at once (the file is built from the stored pieces, one page read at a time), and backups over 4 GB use ZIP64
- [ ] *Import backup* asks for the file (any type, because iOS does not know `.zip` in some places), checks that it is a backup, says what it contains ("12 mangas, 340 chapters") and asks to confirm
- [ ] Import adds what is missing and replaces what has the same id; nothing that is not in the backup is deleted. Preferences come from the backup
- [ ] Import also reads the file piece by piece, so a backup bigger than the memory works
- [ ] While exporting or importing a line shows the progress ("Exporting… 120 of 900 files") and the buttons are disabled; errors show a short notice ("That file is not a Manga Reader backup.")

**Plan**

| Item | Change | Files |
|---|---|---|
| Storage | `usage()` returns used and available bytes (`navigator.storage.estimate()`; unknown → null). `fileIds()` lists the stored files. In memory for tests | `lib/web/storage*.dart` |
| ZIP writer | Our own writer (no package): stored entries, CRC-32, ZIP64 when an offset or size passes 4 GB. It works on pieces (header bytes + a stored file), so the browser can join Blobs without copying them into memory | `lib/web/zip.dart` (writer next to the reader, also used later by R8) |
| Backup | `exportBackup(storage, kinds, prefs, onProgress)` and `readBackup(file)` / `importBackup(…)`. In the browser the result is a `Blob` built from the pieces, shared with `navigator.share({files})` or downloaded; import reads the picked `File` with `slice()` (central directory first, then one entry at a time). On the VM the same code works on bytes, for tests | `lib/web/backup.dart`, `backup_browser.dart`, `backup_vm.dart` (new); `files*.dart` gets `pickFile()` that returns a handle instead of the bytes |
| Screen | Settings gets the *Storage* section: `GroupedList` rows, `ProgressLine` for the space, two `BlockButton`s, `Notice` for progress and results. Confirmation before import as an inline panel (`Surface` with *Import* and *Cancel*), not a system dialog | `settings_screen.dart` |
| App | Reads usage when Settings opens; counts mangas, chapters and pages; runs export and import; after import reloads mangas, chapters, covers and preferences; keeps the last backup date in the preferences | `app.dart` |
| Docs | README (structure), this file, DESIGN (Settings › Storage) | `README.md`, `docs/REQUIREMENTS.md`, `docs/DESIGN.md` |

**Tests to add**
- ZIP writer: what it writes, our reader reads back (names, bytes, CRC); ZIP64 fields when the limit is lowered for the test
- Backup round trip with `MemoryStorage`: export, import into an empty storage, same records, files and preferences
- Import merges: an existing manga not in the backup stays; one with the same id is replaced
- A file that is not a backup gives the notice and changes nothing
- Settings shows the counts, "Last backup: never", and after export "today"

**Verification:** `check_rules`, `analyze`, `test`; in Chrome: export (download), clear the site data, import, everything back including progress; on the iPhone: export to Files through the share sheet, delete and reinstall the app, import.

**Out of scope:** automatic or scheduled backups (a PWA cannot run in the background), iCloud sync between devices, exporting one manga as CBZ (R8), deleting (R13).

---

## R10 · Home
**Status:** ⚪ Pending

**What:** continue reading (with saved page) and recents, with persistent progress.

---

## R11 · Align existing UI with the design
**Status:** 🟢 Done · **Commit:** `R11: Align existing UI with the design`

**What:** bring what R0 already built in line with `docs/DESIGN.md` and the prototype.

**Acceptance criteria**
- [x] Library: Filters and Add manga (+) share one pill; the filter row has its own background
- [x] Accent color: all 7 options (5 system colors, Monochrome and a custom picker)
- [x] Text on orange is black in both themes
- [x] Theme selector is 44 px high
- [x] With the system's "Reduce Motion" on, no block animates
- [x] With the system's "Increase Contrast" on, bars show a visible border across the app
- [x] No scroll bars anywhere in the app; scrolling still works with touch, mouse and trackpad
- [x] Wide windows (desktop, web): cards have a maximum width and the grid adds columns

**Plan**

| Item | Change | Files |
|---|---|---|
| Shared pill | Wrap Filters and + in one `Surface`, and the filter row in another. The screen composes existing blocks; no new block | `library_screen.dart` |
| 7 accent colors | Add Monochrome (the text color of each theme) and a custom color to the accent presets. `SwatchPicker` selects by position instead of by color, so a custom color equal to a preset is not confused with it. The seven fit in one row on a 360 px screen | `style.dart`, `swatch_picker.dart`, `settings_screen.dart`, `app.dart` |
| Custom picker | New `ColorPicker` block, built in-house: saturation/brightness square, hue bar and hex field. Opens below the swatches when the custom one is selected | `color_picker.dart` (new) |
| Black on orange | Lower the luminance threshold in `onAccent` from 0.45 to 0.32. Among the presets, only light-theme orange changes | `style.dart` |
| Theme selector | `Segmented` is 44 px high by default, with an option to hide its inner track, as in the prototype | `segmented.dart`, `settings_screen.dart` |
| Reduce Motion | One helper in `lib/base/` returns a zero duration when the setting is on; everything that animates uses it | `style.dart`, `pressable.dart`, `segmented.dart`, `floating_tab_bar.dart`, `page_thumb.dart`, `hideable.dart` |
| Increase Contrast | `StyleData` gets a high-contrast flag that turns the thin line into the text color; blocks that draw the line pick it up unchanged | `style.dart`, `app.dart` |
| No scroll bars | App-wide scroll behavior without scroll bars that also accepts mouse dragging | `app.dart` |
| Wide windows | Cards up to 220 px wide; the grid adds columns. Phones from 360 to 440 px keep two | `library_screen.dart` |

Also: `ColorPicker` in the catalog and in the `README.md` block table, and `docs/DESIGN.md` updated to say the picker is our own (it now says the system's).

**Tests to add** (`test/widget_test.dart`)
- Text color on every preset, in both themes
- Seven swatches in one row at 360 px; choosing Monochrome and a custom color changes the accent
- Theme selector at least 44 px high
- With Reduce Motion, nothing animates; with Increase Contrast, the line uses the text color
- No scroll bar on Windows; two columns at 360 and 440 px, more at 1280 px

**Verification:** `check_rules`, `analyze` and `test`, then on Windows: resize the window from phone width to full screen, drag with the mouse, try the seven colors in both themes, and turn on a Windows contrast theme. Flutter on Windows does not report Reduce Motion, so that one is covered by tests only until it is tried on a phone.

**Out of scope:** remembering the chosen color after a restart (R2).

**Decisions**
- A custom color too close to the background is adjusted slightly so it stays visible.
- `EdgeFade` and `Hideable` are added to the catalog (rule 8).
- Increase Contrast and Reduce Motion are covered by tests; both are still to be tried on a real device.

---

## R12 · User lists
**Status:** ⚪ Pending · **Commit:** —

**What:** create custom lists ("New library" in the prototype) and define how a manga enters Favorites, Reading, To read or a custom list.

**To define in the plan:** where lists are created (the Library + button stays as Add manga), and whether Reading is set by hand or follows progress.

**Visible result:** Library filters show the user's lists with the mangas assigned to them.

**Depends on:** R2, R3.

---

## R13 · Delete mangas and chapters
**Status:** ⚪ Pending · **Commit:** —

**What:** delete a manga (with its chapters) or a single chapter, always with a confirmation first.

**To define in the plan:** where the action lives; the design does not include it.

**Visible result:** the deleted item disappears and its files are removed from the device's storage.

**Depends on:** R2, R3, R4, R5.
