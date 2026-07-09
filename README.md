<a href="https://icons.obra.studio"><img src="images/logo-obra.svg" alt="Obra Icons" width="72" height="72"></a>

# Obra Icons for Flutter

**1,047 consistent, beautifully crafted UI icons — usable with the native `Icon()` widget.**

[Obra Icons](https://icons.obra.studio) packaged as a Flutter icon font.

[![pub version](https://img.shields.io/pub/v/obra_icons.svg)](https://pub.dev/packages/obra_icons)
[![pub points](https://img.shields.io/pub/points/obra_icons)](https://pub.dev/packages/obra_icons/score)
[![platform](https://img.shields.io/badge/platform-flutter-blue.svg)](https://flutter.dev)
[![license: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

Obra Icons is a set of open-source, neutral-style system symbols for designers and
developers. Every icon is crafted on a consistent grid so the whole set shares the
same readability, weight, and pixel precision. This package ships them as a single
TTF font plus type-safe `IconData` constants — so you use them exactly like Flutter's
built-in `Icons`, with full support for `size`, `color`, and theming.

[![icon demo](images/obra-preview.png)](https://icons.obra.studio)

All icons are free for both personal and commercial use. [Browse the full set →](https://icons.obra.studio)

## Features

- **1,047 icons** spanning UI, files, finance, media, devices, weather, food and more.
- **Native `Icon()` widget** — works with `size`, `color`, `IconButton`, `IconTheme`, etc.
- **Type-safe constants** — autocompletion via `ObraIcons.academic_cap`.
- **Dynamic lookup** — resolve any icon by its original name with `ObraIcons.byName`.
- **Full catalog** — iterate `ObraIcons.all` to build pickers and galleries.
- **Single font asset** — no platform channels, no native dependencies.
- **MIT licensed.**

## Installation

Add the dependency in your `pubspec.yaml`:

```yaml
dependencies:
  obra_icons: ^1.1.0
```

Then fetch it:

```bash
flutter pub get
```

Import it where you need it:

```dart
import 'package:obra_icons/obra_icons.dart';
```

## Usage

### Basic

```dart
import 'package:flutter/material.dart';
import 'package:obra_icons/obra_icons.dart';

Icon(ObraIcons.academic_cap, size: 24, color: Colors.blue);
```

### In a button

```dart
IconButton(
  icon: const Icon(ObraIcons.add),
  onPressed: () => print('tapped'),
);
```

### Look up an icon by its original name

Names use the original kebab-case keys from [icons.obra.studio](https://icons.obra.studio):

```dart
final IconData? icon = ObraIcons.byName['academic-cap'];
```

### Iterate every icon (e.g. for a picker or gallery)

```dart
for (final IconData iconData in ObraIcons.all) {
  // build a grid tile, etc.
}
```

## API

| Member | Type | Description |
| --- | --- | --- |
| `ObraIcons.<name>` | `IconData` | A `const` icon, e.g. `ObraIcons.academic_cap`. |
| `ObraIcons.byName` | `Map<String, IconData>` | Lookup by original kebab-case name, e.g. `'academic-cap'`. |
| `ObraIcons.all` | `List<IconData>` | Every icon, for building pickers and galleries. |
| `ObraIcons.names` | `List<String>` | Every original kebab-case name, in the same order as `all`. |
| `ObraIcons.nameOf(icon)` | `String?` | Reverse lookup: the original name for an `IconData`, or `null`. |
| `ObraIcons.byCodePoint` | `Map<int, String>` | Reverse lookup keyed by font code point. Backs `nameOf`. |
| `ObraIcons.reservedRemap` | `Map<String, String>` | Names renamed as constants, e.g. `'export'` → `'icon_export'`. |
| `ObraIcons.fontFamily` | `String` | The font family name (`'ObraIcons'`). |
| `ObraIcons.fontPackage` | `String` | The owning package (`'obra_icons'`). |

### Right-to-left (RTL) locales

Directional icons — arrows, chevrons, carets, back/forward, log-in/out, send,
backspace and similar — are shipped with `matchTextDirection: true`, so Flutter
flips them automatically in RTL locales (Arabic, Hebrew, Persian, …). Icons
whose direction is absolute rather than reading-relative (maps and turn
indicators, text alignment, media transport, mouse buttons) are intentionally
left unmirrored.

### Tree-shaking

Referencing individual constants (`ObraIcons.academic_cap`) lets Flutter
tree-shake unused glyphs out of the bundled font in release builds. The
collection members — `all`, `names`, `byName`, `byCodePoint` — reference
**every** icon, which marks the whole set as used and disables that
tree-shaking. Use them for pickers and galleries; on app screens that need only
a handful of icons, prefer the named constants directly.

> **Note:** A few upstream names are Dart reserved words and are prefixed with `icon_`
> in the constant API (e.g. `export` → `ObraIcons.icon_export`, `function`, `switch`).
> Their original names remain unchanged in `ObraIcons.byName`.

## Example

A searchable, tap-to-copy gallery of the full icon set lives in [`example/`](example/):

```bash
cd example
flutter run
```

## Regenerating the font

The font and Dart bindings are generated from the upstream
[Obra Icons](https://github.com/Obra-Studio/obra-icons-mr) SVGs. See
[`tool/README.md`](tool/README.md) for the pipeline (download → expand strokes →
build TTF → emit Dart).

## License

Released under the [MIT License](LICENSE). Icon artwork © [Obra Studio](https://icons.obra.studio).
