# Manga Reader

Cross-platform manga reader (iOS, Android, web and desktop) built with Flutter.
The functional and visual spec is in [`docs/DESIGN.md`](docs/DESIGN.md). The reference design is the Claude canvas "Manga Reader", saved as [`docs/VISUAL_PROTOTYPE.html`](docs/VISUAL_PROTOTYPE.html).

## Getting started

Required besides Flutter: Rust (`winget install Rustlang.Rustup` on Windows). On Windows, also turn on Developer Mode (`start ms-settings:developers`): Flutter needs it to build with plugins. Rust is compiled automatically by `flutter run` and `flutter build`.

```bash
# 1. Generate the platform folders (does not touch lib/ or test/)
flutter create . --project-name manga_reader --platforms=android,ios,web,windows,macos,linux

# 2. Run
flutter run

# 3. Check before every commit
dart run tool/check_rules.dart
flutter analyze
flutter test
```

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
  data/      Data (sample data for now).
  native/    Door to Rust. `engine.dart` is ours; the rest is generated.
  app.dart   Root: theme, accent color and navigation between screens.
  main.dart  Starts the Rust engine and the app.
native/      Rust code (crate `manga_engine`).
  src/api/         Functions that Flutter can call
  rust_builder/    Build glue (cargokit), not edited by hand
tool/
  check_rules.dart   Checks the import and package rules below automatically.
```

There are no layers (no repositories, services or use cases). There are **blocks** and **screens that compose them**.

## Project rules

1. **One block = one file = one component.** If it needs its own data class (for example `GroupRow`), it lives in the same file.
2. **A block only imports Flutter and `lib/base/`.** Never another block, a screen, `data/` or `app.dart`. That way it can be changed, replaced or deleted without breaking other blocks.
3. **A block has no business logic.** It receives data and reports through callbacks (`onTap`, `onChanged`). It does not know what a manga is or where it is stored.
4. **Everything visual comes from `Style`.** No block writes loose colors, radii or sizes; it takes them from `Style.of(context)`. Changing the app's style = changing `base/style.dart`.
5. **A block works on its own.** If there is no `Style` above it, it uses the default light style. It can be tested in isolation.
6. **Screens do not know each other.** Navigation is decided in `app.dart` and reaches each screen as callbacks.
7. **No external packages**, except those approved below. If one becomes essential (for example, to read PDFs), it is isolated in **a single block** that wraps it, and listed below. If the package changes tomorrow, only that block changes. Rust is isolated the same way: only `main.dart` and `app.dart` may import `lib/native/`.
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
| What Rust does                     | `native/src/api/`, then regenerate |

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

## Approved external packages

| Package | Version | What for | Isolated in |
|---------|---------|----------|-------------|
| `flutter_rust_bridge` | 2.13.0 | Call Rust from Flutter | `native/` and `lib/native/` |

After changing `native/src/api/`, regenerate the bindings:

```bash
cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked   # only once
flutter_rust_bridge_codegen generate
```
