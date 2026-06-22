# obra_icons font generator

Regenerates `fonts/ObraIcons.ttf` and `lib/obra_icons.dart` from upstream
[Obra Icons](https://github.com/Obra-Studio/obra-icons-mr) SVGs.

## Requirements
- Node 18+ and the `gh` CLI (authenticated).

## Run
```bash
cd tool
npm install
npm run generate
```

## Pipeline
1. Download upstream SVGs (`packages/website/src/lib/svgs`) via `gh api` tarball.
2. Expand strokes to filled outlines with `oslllo-svg-fixer` (icon fonts need
   filled paths — stroked paths render as blank glyphs).
3. Build `ObraIcons.ttf` + a codepoint map with `fantasticon`.
4. Emit `lib/obra_icons.dart` (snake_case constants + `byName` + `all`).
