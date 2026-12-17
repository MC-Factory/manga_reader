# Manga Reader — Design specification

Dec 8, 2026 · @Anonimo

## Summary

Manga Reader is an iPhone app, installed from Safari as a web app (PWA), to organize and read your own manga offline: the user creates mangas, adds chapters to them from images or CBZ/ZIP files, and reads them full screen. The reference design is an interactive prototype in the canvas [Manga Reader](https://claude.ai/artifact/BtypCWkrgixHBQktUQXCLf), with a flat, minimalist style, light and dark themes, and a configurable accent color.

The prototype covers four tabs (Library, Home, Create and Settings), the view of each manga, creating and editing mangas and chapters, and a reader with three modes. It is shown in six screen sizes, from iPhone 13 to Galaxy A55.

## Navigation

A floating bar at the bottom, icons only, leads to the four tabs; the active one is filled with the accent color. The bar is hidden inside the reader, and on a manga's screens it marks the tab the user came from.

| Tab | Icon | Leads to |
| --- | --- | --- |
| Library | Book | Mangas in a grid, search and filters |
| Home | House | Continue reading and recents |
| Create | Square with + | Create manga or edit manga |
| Settings | Sliders | Theme, accent color and information |

From Library, Home or Create the user enters a manga's view; from there, a chapter in the reader, or creating or editing a chapter. The back button always returns to the previous step: from the reader to the chapter list, and from there to the originating tab.

## Screens

### Library

- At the top, a pill-shaped search field and, to its right, a group with two round buttons: **Filters** (funnel) and **Add manga** (+), which opens Create. User-defined lists ("New library" in the prototype) are a separate future requirement (R12).
- The filters All, Favorites, Reading and To read only appear when tapping the funnel; when hidden, the filter returns to All.
- Mangas are shown in two columns (more on wide windows): cover, title and current chapter in a card. Search filters while typing and shows "No results" if nothing matches.

### Home

- **Continue reading:** a card with cover, title, chapter, current page and progress bar. Opens the reader at that page.
- **Recents:** horizontal row of cards that open the manga's view.

### Create

Two options, each in its own card:

- **Create manga:** cover (upload image) and name. Saving opens the view of the new manga, still without chapters.
- **Edit manga:** list of mangas; choosing one lets the user change its name and cover. Includes a link to see its chapters.

### Manga view

- Large cover, title, number of chapters and which one the reader is on.
- Main button **Continue Ch. N**, hidden if the manga has no chapters.
- **+ Create chapter** button above the list.
- Chapter list, newest to oldest: read ones in gray with ✓, the current one marked "Reading", and a pencil on each row to edit it.
- Flat round buttons: back (top left) and edit manga (top right).

### Create and edit chapter

1. **Source:** *Images* (several at once, sorted by name) or a *CBZ/ZIP* file, chosen from the Files app. *Import from PDF* is postponed (R7). When editing, the existing pages are loaded.
2. **Chapter:** number (the next one is suggested) and optional title. Warns if the number already exists.
3. **Pages:** numbered thumbnails in three columns, with *First* and *Last* tags. Tapping one shows a bar with move to start, left, right, to end, use as manga cover, and remove. The *Reverse* and *By name* buttons reorder everything.
4. **Add pages:** From Images or CBZ/ZIP; new ones go at the end.
5. **Save:** disabled while something is missing, with the reason below. Saving returns to the manga view with a notice.

### Settings

- **Appearance:** segmented control System, Light or Dark.
- **Accent color:** five system colors, Monochrome and a free picker of our own (saturation/brightness square, hue bar and hex). A free color almost equal to the background is adjusted a little so it stays visible.
- **Information:** storage (only on this device) and version.

## Reader

The page takes up 100% of the screen and the controls float on top, as in a video player: a tap anywhere shows or hides them with a smooth slide. They are visible when a chapter opens.

- **Top bar:** back to the chapter list, manga name and "Chapter N".
- **Bottom bar:** page arrows, "Page X of Y" counter, progress bar in the accent color and the mode selector. Its height does not change when switching modes.

| Mode | How to advance | Progress |
| --- | --- | --- |
| Manga (default) | Swipe right; the left arrow goes to the next page | Fills from right to left |
| Western | Swipe left; the right arrow goes to the next page | Fills from left to right |
| Scroll | Pages one below another; scroll down | Follows the visible page; no arrows |

- **Changing chapter:** in Manga and Western, the last page moves on to the next chapter and the counter announces it. In Scroll, swiping up again while at the end moves to the next one, and swiping down while at the start returns to the previous one. It only changes if the user was already at the edge before the gesture.
- **No scroll bars** anywhere in the app; swiping works the same.

## Visual style

The style is flat and minimalist: solid color surfaces with a thin line, no transparency, blur, highlights or shadows. The only strong color is the accent, reserved for the selected item and the primary action.

| Token | Light | Dark |
| --- | --- | --- |
| Background | #FFFFFF | #000000 |
| Text | #111113 | #F5F5F7 |
| Secondary text | #6C6C72 | #98989F |
| Surface (bars, panels, cards) | #F2F2F7 | #1C1C1E |
| Thin line | black at 6% | white at 8% |

- **Accent color:** Blue (#007AFF / #0A84FF), Pink, Green, Orange, Purple, Monochrome or a custom one. Each system color has a light and a dark variant.
- **Text on the accent color:** white or black depending on contrast, calculated automatically. On orange (both themes) and on light colors it is black.
- **Shapes:** panels with 24–26 px corners, pill-shaped buttons and tabs, round icon buttons of 44–48 px.
- **Typography:** system font (SF Pro on iPhone). Large title of 34 px in bold, body of 16 px, section labels of 13 px in gray.
- **Touch:** touch targets of at least 44 px; buttons shrink slightly when pressed.
- **Accessibility:** with "Reduce Transparency" surfaces are solid, with "Reduce Motion" animations are removed, and with "Increase Contrast" bars show a visible border.

## Devices and safe areas

The interface is fluid and positioned relative to each phone's safe areas: the top bars sit below the notch, the Dynamic Island or the status bar, and the bottom ones above the home or gesture bar. The canvas shows six reference sizes.

| Device | Screen (px) | Top safe area | Bottom safe area |
| --- | --- | --- | --- |
| iPhone 16 Pro Max · Plus / Pro Max | 440 × 956 | 62 | 34 |
| Galaxy A53 · A54 · A55 | 412 × 915 | 32 | 20 |
| iPhone 14 Pro · 15 · 16 · 16 Pro | 402 × 874 | 62 | 34 |
| iPhone 13 · 14 | 390 × 844 | 47 | 34 |
| Galaxy S+ · Ultra (2022+) | 384 × 832 | 32 | 20 |
| Galaxy S22 · S23 · S24 | 360 × 780 | 32 | 20 |

On a real phone, the `auto` mode fills the whole screen and uses the system's safe areas. The Galaxy S, the narrowest, is the design limit: the row of seven colors just fits.

## Prototype versus real app

The canvas is a navigable prototype, not an installable app: everything created or edited is lost on reload. The real app is built in Flutter as an installable web app, requirement by requirement.

| Feature | In the prototype | In the real app |
| --- | --- | --- |
| Save mangas, chapters and preferences | In memory only | On the iPhone, in the browser's storage (IndexedDB and OPFS) |
| Import PDF | Counts the pages; they appear blank and numbered | Postponed (R7) |
| Images to PDF | Saves the images as a chapter; does not generate the file | Replaced by exporting a chapter or manga as CBZ (R8) |
| Sample mangas | Four made-up ones with sample panels | User data |
| Choose folder on iPhone | Not available in Safari | Not available either; a CBZ/ZIP file is used instead |
