/**
 * Post-install patch for fantasticon on Windows.
 *
 * Applies two fixes to fantasticon's bundled dist:
 *
 * 1. glob({ windowsPathsNoEscape: true }) — on Windows, path.join() returns
 *    backslash paths; glob v13 requires forward slashes. The windowsPathsNoEscape
 *    option makes glob convert backslashes to forward slashes automatically.
 *
 * 2. DEFAULT_START_CODEPOINT 0xe000 — fantasticon's default is 0xF101; obra_icons
 *    requires codepoints to start at the Private Use Area start (0xe000 = 57344).
 */

import { readFile, writeFile } from 'node:fs/promises';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const CHUNK = join(__dirname, 'node_modules', 'fantasticon', 'dist', 'chunk-I73JJ2KG.js');

let src = await readFile(CHUNK, 'utf8');
let changed = false;

// Patch 1: glob windowsPathsNoEscape
const glob1 = 'const files = await glob(globPath, {});';
const glob2 = 'const files = await glob(globPath, { windowsPathsNoEscape: true });';
if (src.includes(glob1)) {
  src = src.replace(glob1, glob2);
  changed = true;
  console.log('[patch-fantasticon] Applied: windowsPathsNoEscape glob patch');
} else if (src.includes(glob2)) {
  console.log('[patch-fantasticon] Already applied: windowsPathsNoEscape glob patch');
} else {
  throw new Error(
    'patch-fantasticon: glob target not found — fantasticon internals likely changed; update the patch'
  );
}

// Patch 2: DEFAULT_START_CODEPOINT → 0xe000
const cp1 = 'var DEFAULT_START_CODEPOINT = 61697;';
const cp2 = 'var DEFAULT_START_CODEPOINT = 57344; // 0xe000 — patched for obra_icons';
if (src.includes(cp1)) {
  src = src.replace(cp1, cp2);
  changed = true;
  console.log('[patch-fantasticon] Applied: DEFAULT_START_CODEPOINT 0xe000 patch');
} else if (src.includes(cp2)) {
  console.log('[patch-fantasticon] Already applied: DEFAULT_START_CODEPOINT 0xe000 patch');
} else {
  throw new Error(
    'patch-fantasticon: DEFAULT_START_CODEPOINT target not found — fantasticon internals likely changed; update the patch'
  );
}

if (changed) {
  await writeFile(CHUNK, src, 'utf8');
  console.log('[patch-fantasticon] Wrote patched', CHUNK);
}
