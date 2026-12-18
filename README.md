# Manga Reader

Manga reader for iPhone, built with Flutter as a Progressive Web App (PWA): it is installed from Safari, works offline and keeps every manga on the device. The app's files are published on GitHub Pages; user data never leaves the phone.
The functional and visual spec is in [`docs/DESIGN.md`](docs/DESIGN.md). The reference design is the Claude canvas "Manga Reader", saved as [`docs/VISUAL_PROTOTYPE.html`](docs/VISUAL_PROTOTYPE.html).

## Getting started

Required: Flutter 3.50 or newer (`flutter upgrade`) and Chrome. Nothing else.

```bash
# Run in Chrome while developing
flutter run -d chrome

# Check before every commit
dart run tool/check_rules.dart
flutter analyze
flutter test

# Build the installable app (what GitHub Pages serves) into build/web
dart run tool/build_web.dart --base-href /manga_reader/
```

## Publish and install on the iPhone

1. Every push to `main` builds the app and publishes it on GitHub Pages (`.github/workflows/deploy.yml`) at `https://<user>.github.io/manga_reader/`.
2. On the iPhone, open that address in **Safari** and tap **Share › Add to Home Screen**.
3. Open it from the Home Screen: it runs full screen and works without a connection from then on.
4. New versions arrive on their own: the next time the app opens with a connection, it downloads the new version and reloads once.

Mangas are stored in the app's storage on the iPhone. Removing the app from the Home Screen or clearing Safari's website data erases them, so keep a backup (R15).

## Requirements

Progress is tracked in [`docs/REQUIREMENTS.md`](docs/REQUIREMENTS.md): one requirement at a time, with an approved plan before implementing and one commit per requirement.

## Structure

```
lib/
  base/      Shared foundation. Only two files, and they rarely change.
    style.dart       Colors, sizes, radii, spacing and typography (design tokens)
    pressable.dart   Touch behavior (shrink on press, semantics)
  blocks/    Building blocks. One file = one independent component.
  screens/   Screens. They only compose blocks.
  data/      Plain data models (Manga, Chapter), with JSON for storage.
    page_order.dart  Natural name order (page2 before page10) and image names
  web/       Door to the browser (dart:js_interop), with a fallback for tests.
    pwa.dart       Installed from the Home Screen or in a browser tab
    storage.dart   Preferences, records and files on the device (IndexedDB)
    files.dart     System file picker and image shrinking
    zip.dart       Reads the images of a CBZ/ZIP file on the device
  app.dart   Root: theme, accent color and navigation between screens.
  main.dart  Starts the app.
web/         Page, manifest, icons and offline service worker (sw.js).
tool/
  check_rules.dart   Checks the import and package rules below automatically.
  build_web.dart     Builds build/web and fills sw.js with the files to cache.
```

There are no layers (no repositories, services or use cases). There are **blocks** and **screens that compose them**.

## Project rules

1. **One block = one file = one component.** If it needs its own data class (for example `GroupRow`), it lives in the same file.
2. **A block only imports Flutter and `lib/base/`.** Never another block, a screen, `data/` or `app.dart`. That way it can be changed, replaced or deleted without breaking other blocks.
3. **A block has no business logic.** It receives data and reports through callbacks (`onTap`, `onChanged`). It does not know what a manga is or where it is stored.
4. **Everything visual comes from `Style`.** No block writes loose colors, radii or sizes; it takes them from `Style.of(context)`. Changing the app's style = changing `base/style.dart`.
5. **A block works on its own.** If there is no `Style` above it, it uses the default light style. It can be tested in isolation.
6. **Screens do not know each other.** Navigation is decided in `app.dart` and reaches each screen as callbacks.
7. **No external packages**, except those approved below. If one becomes essential (for example, to read PDFs), it is isolated in **a single block** that wraps it, and listed below. If the package changes tomorrow, only that block changes. The browser is isolated the same way: only `lib/web/` uses `dart:js_interop`, and only `main.dart` and `app.dart` may import `lib/web/`.
8. **Every new block is added to the catalog** (`screens/catalog_screen.dart`) so it can be reviewed without navigating the app.
9. **Accessible by default:** touch targets of at least 44 px, `semanticLabel` on icon-only buttons, sufficient contrast (text on the accent color is chosen automatically: black or white).
10. **Everything in English:** code, comments, app text, documents, file names and commit messages.
11. **Project documents live inside the project:** `README.md` at the root, the rest in `docs/`.

### Changing something without breaking the project

| I want to change…                  | I only touch…                |
|------------------------------------|------------------------------|
| A color, radius, size or font      | `lib/base/style.dart`        |
| How a block looks or behaves       | Its file in `lib/blocks/`    |
| Which blocks a screen uses         | Its file in `lib/screens/`   |
| Navigation or tabs                 | `lib/app.dart`               |
| What the browser does (storage…)   | `lib/web/`                   |
| Page, icons, offline behavior      | `web/`, `tool/build_web.dart` |

## Available blocks

| Block             | What for                                   |
|-------------------|--------------------------------------------|
| `Surface`         | Flat panel with a thin line                |
| `BlockButton`     | Text button: primary, secondary or plain   |
| `CircleIconButton`| Round icon-only button                     |
| `Segmented`       | Pick one option among 2–4                  |
| `ChipBar`         | Horizontal filters                         |
| `SearchField`     | Search field                               |
| `FloatingTabBar`  | Floating bottom icon bar                   |
| `GroupedList`     | Grouped list (settings, chapters)          |
| `SectionLabel`    | Small section title                        |
| `LargeTitle`      | Large screen title                         |
| `CoverCard`       | Cover with title                           |
| `ProgressLine`    | Progress bar (normal or reversed)          |
| `SwatchPicker`    | Color picker                               |
| `ColorPicker`     | Free color: square, hue bar and hex        |
| `PageThumb`       | Numbered page thumbnail                    |
| `Notice`          | Short notice                               |
| `EdgeFade`        | Fade content under the bars                |
| `Hideable`        | Show/hide floating controls                |
| `ActionCard`      | Panel with icon, title and subtitle that leads somewhere |
| `FieldRow`        | Label and text field in one panel          |
| `CoverImage`      | Cover at a fixed size, or its placeholder  |
| `TagText`         | Short accent label, such as "Reading"     |

## Approved external packages

None. `dart:js_interop` is part of the Dart SDK, not a package. A package approved in the future is listed here with its version, purpose and the module that isolates it.
