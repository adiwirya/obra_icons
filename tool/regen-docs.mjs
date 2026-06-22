/**
 * Re-emit lib/obra_icons.dart from the CURRENTLY GENERATED file, reusing
 * generate.mjs's emitDart() (which now adds a dartdoc comment per icon).
 *
 * This avoids re-running the full upstream pipeline (gh + fantasticon): it
 * reconstructs the { kebab-name -> codepoint } map by parsing the existing
 * lib, then hands it back to emitDart for identical, doc-commented output.
 *
 * Future full regenerations via `npm run generate` already include the docs.
 */
import { readFile } from 'node:fs/promises';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { emitDart } from './generate.mjs';

const __dirname = dirname(fileURLToPath(import.meta.url));
const LIB = join(__dirname, '..', 'lib', 'obra_icons.dart');

const src = await readFile(LIB, 'utf8');

// ident -> codepoint, from the `static const IconData <ident> = IconData(0x..` lines.
const identToCp = new Map();
// `\s*` (not a literal ` = `) so this matches whether the declaration is on one
// line or wrapped onto two by `dart format`.
for (const m of src.matchAll(/static const IconData (\w+)\s*=\s*IconData\((0x[0-9a-fA-F]+)/g)) {
  identToCp.set(m[1], parseInt(m[2], 16));
}

// kebab-name -> codepoint, from the `byName` map entries: `'kebab-name': <ident>,`.
const codepoints = {};
for (const m of src.matchAll(/^\s*'([a-z0-9]+(?:-[a-z0-9]+)*)':\s*(\w+),$/gm)) {
  const [, name, ident] = m;
  const cp = identToCp.get(ident);
  if (cp === undefined) throw new Error(`No codepoint for ident ${ident} (name ${name})`);
  codepoints[name] = cp;
}

const count = Object.keys(codepoints).length;
if (count < 1000) throw new Error(`Only parsed ${count} icons — aborting.`);
console.log(`Parsed ${count} icons from existing lib; re-emitting with docs…`);

await emitDart(codepoints);
