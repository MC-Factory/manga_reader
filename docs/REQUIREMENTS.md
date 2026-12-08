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
| R11 | Align existing UI with the design | 🟢 Done |
| R12 | User lists | ⚪ Pending |
| R13 | Delete mangas and chapters | ⚪ Pending |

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

**Acceptance criteria**
- [ ] A page can be used as the manga's cover
- [ ] Warns when the chapter number already exists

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

**Acceptance criteria**
- [ ] A page can be used as the manga's cover
- [ ] Warns when the chapter number already exists (other than its own)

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

**Visible result:** the deleted item disappears and its files are removed from the device.

**Depends on:** R2, R3, R4, R5.
