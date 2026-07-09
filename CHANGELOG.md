## 1.1.0

* Mirror directional icons (arrows, chevrons, carets, back/forward, log-in/out, send, backspace, …) in right-to-left locales via `matchTextDirection: true`. Absolute-direction icons (maps, text alignment, media transport, mouse buttons) are intentionally left unmirrored.
* Add `ObraIcons.names` — every original kebab-case name, ordered to match `all`.
* Add reverse lookup: `ObraIcons.nameOf(icon)` and the backing `ObraIcons.byCodePoint` map.
* Add `ObraIcons.reservedRemap`, exposing the reserved-word renames (e.g. `export` → `icon_export`) so pickers no longer need to hard-code them.
* Document icon tree-shaking behaviour in the API docs and README.
* Pin icon code points via a `tool/codepoints.json` lock so an icon's code point stays stable across regenerations; a test guards against drift.
* No icon, code point, or font asset changes — fully backward compatible with 1.0.0.

## 1.0.0

* Initial release: full Obra Icons set as a Flutter icon font.
* Based on [Obra Icons](https://icons.obra.studio) v1.23.1 — 1,047 icons.
* `ObraIcons` class with snake_case `IconData` constants.
* `ObraIcons.byName` lookup map (original kebab-case keys) and `ObraIcons.all` list.
