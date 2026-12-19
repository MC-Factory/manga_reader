# Manga Reader

Manga reader for Android: a native app in Kotlin and Jetpack Compose with an engine in Rust. It works offline and keeps every manga on the phone.
The functional and visual spec is in [`docs/DESIGN.md`](docs/DESIGN.md). The reference design is the Claude canvas "Manga Reader", saved as [`docs/VISUAL_PROTOTYPE.html`](docs/VISUAL_PROTOTYPE.html).

Until R6 the app was built with Flutter; that code is in the git history (last commit: `3b44134`).

## Getting started

Required:

- **Android Studio**, with SDK platform 37 and an NDK (*Settings › Languages & Frameworks › Android SDK › SDK Tools › NDK*)
- **Rust** (`winget install Rustlang.Rustup`) with the phone's target: `rustup target add aarch64-linux-android`
- **cargo-ndk**: `cargo install cargo-ndk`

Open this folder in Android Studio (*File › Open*), choose the phone and press *Run*. Gradle compiles the Rust engine, writes its Kotlin bindings and builds the app; there are no extra steps.

From a terminal, with `JAVA_HOME` set to Android Studio's `jbr` folder:

```powershell
# Check before every commit
cargo test --manifest-path native/Cargo.toml
.\gradlew test assembleDebug

# Install on the connected phone
.\gradlew installDebug
```

The app is built for 64-bit ARM phones (`arm64-v8a`), Android 8.0 or newer. Every push also builds it on GitHub (`.github/workflows/android.yml`) and leaves the APK as an artifact of the run.

### Phone over Wi-Fi

1. On the phone: *Developer options › Wireless debugging › Pair device with pairing code*.
2. `adb pair <ip>:<pairing port> <code>` (only the first time), then `adb connect <ip>:<port>` with the port shown on the Wireless debugging screen. The port changes when wireless debugging is turned off and on.

## Requirements

Progress is tracked in [`docs/REQUIREMENTS.md`](docs/REQUIREMENTS.md): one requirement at a time, with an approved plan before implementing and one commit per requirement.

## Structure

```
app/src/main/java/com/mcfactory/mangareader/
  ui/base/      Shared foundation. Only two files, and they rarely change.
    Style.kt         Colors, sizes, radii, spacing and typography (design tokens)
    Pressable.kt     Touch behavior (shrink on press, semantics)
  ui/blocks/    Building blocks. One file = one independent component.
  ui/screens/   Screens. They only compose blocks.
  data/         Plain data (Manga, Chapter, ChapterDraft): JSON, order and search.
  native/
    Engine.kt        The only door to the Rust engine
  App.kt        Root: theme, preferences and navigation between screens.
  MainActivity.kt    Starts the app.
app/src/main/res/    Icons, app name and the window's first color.
app/src/test/    Unit tests of the Kotlin side (JUnit).
native/src/     Rust crate `manga_engine`; what it exports reaches Kotlin through UniFFI.
  library.rs       The library folder: records (JSON) and files (covers, pages)
  drafts.rs        Pages of a chapter that is not saved yet, and their order by name
  zip_import.rs    Reads the pages of a CBZ/ZIP file
  images.rs        Picked pictures: right side up, smaller, as JPEG
  lib.rs           Engine version
```

Not in git, because the build makes them: `app/src/main/jniLibs/` (compiled engine) and `app/build/generated/uniffi/` (Kotlin bindings).

There are no layers (no repositories, services or use cases). There are **blocks** and **screens that compose them**.

## Project rules

1. **One block = one file = one component.** If it needs its own data class (for example `GroupRow`), it lives in the same file.
2. **A block only imports Compose and `ui/base`.** Never another block, a screen, `native` or `App.kt`. That way it can be changed, replaced or deleted without breaking other blocks.
3. **A block has no business logic.** It receives data and reports through callbacks. It does not know what a manga is or where it is stored.
4. **Everything visual comes from `Style`.** No block writes loose colors, radii or text styles; it takes them from `LocalStyle.current`.
5. **A block works on its own.** If nothing provides a style above it, it uses the default light one.
6. **Screens do not know each other.** Navigation is decided in `App.kt` and reaches each screen as callbacks.
7. **No external packages** beyond AndroidX, Compose and the Kotlin standard library, except those approved below, each isolated in one module.
8. **Only `native/Engine.kt` uses the Rust bindings**, and only `App.kt` uses `Engine`.
9. **Accessible by default:** touch targets of at least 44 dp, a label on icon-only buttons, sufficient contrast (text on the accent color is chosen automatically: black or white).
10. **Everything in English:** code, comments, app text, documents, file names and commit messages.
11. **Project documents live inside the project:** `README.md` at the root, the rest in `docs/`.

### Changing something without breaking the project

| I want to change…               | I only touch…              |
|---------------------------------|----------------------------|
| A color, radius, size or font   | `ui/base/Style.kt`         |
| How a block looks or behaves    | Its file in `ui/blocks/`   |
| Which blocks a screen uses      | Its file in `ui/screens/`  |
| Navigation or tabs              | `App.kt`                   |
| What the engine does            | `native/src/`, `Engine.kt` |

## Available blocks

| Block              | What for                                |
|--------------------|-----------------------------------------|
| `Surface`          | Flat panel with a thin line             |
| `Segmented`        | Pick one option among 2–4               |
| `FloatingTabBar`   | Floating bottom icon bar                |
| `GroupedList`      | Grouped list: picture, title, value     |
| `SwatchPicker`     | Pick one color circle in a row          |
| `ColorPicker`      | Pick a free color: square, hue bar, hex |
| `SectionLabel`     | Small section title                     |
| `LargeTitle`       | Large screen title with subtitle        |
| `ActionCard`       | Card with icon that leads somewhere     |
| `FieldRow`         | Label and text field in a panel         |
| `CoverImage`       | Cover at a fixed size, or a flat color  |
| `CoverCard`        | Cover with title and subtitle below     |
| `PageThumb`        | Numbered page thumbnail, selectable     |
| `Notice`           | Short notice in the accent color        |
| `TagText`          | Short bold label in the accent color    |
| `SearchField`      | Search field                            |
| `ChipBar`          | Row of filters, one selected            |
| `CircleIconButton` | Round icon-only button                  |
| `BlockButton`      | Button with text: 3 styles              |
| `EdgeFade`         | Fades a list under the bars             |
| `Hideable`         | Slides floating controls in and out     |
| `ProgressLine`     | Thin progress bar, fills either way     |

The other blocks of the Flutter version are ported with the requirement that needs them.

## Approved external packages

| Package | Version | What for | Isolated in |
|---|---|---|---|
| [UniFFI](https://github.com/mozilla/uniffi-rs) (Rust) | 0.33.0 | Generates the Kotlin side of the Rust engine | `native/`, `native/Engine.kt` |
| [JNA](https://github.com/java-native-access/jna) | 5.19.1 | Required by the code UniFFI generates | Generated bindings only |
| [image](https://github.com/image-rs/image) (Rust) | 0.25.10 | Reads, turns and shrinks pictures; only JPEG, PNG, WebP and GIF | `native/src/images.rs` |
| [zip](https://github.com/zip-rs/zip2) (Rust) | 9.10.0 | Reads CBZ/ZIP files; only deflate | `native/src/zip_import.rs` |
| [JUnit 4](https://github.com/junit-team/junit4) | 4.13.2 | Kotlin unit tests; not in the app | `app/src/test/` |
