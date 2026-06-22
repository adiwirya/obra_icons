import { execSync } from 'node:child_process';
import { mkdir, rm, readdir, writeFile, cp } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import svgFixer from 'oslllo-svg-fixer';
import { generateFonts } from 'fantasticon';

// Dart reserved words and built-in identifiers that cannot be used as variable names.
const DART_RESERVED = new Set([
  // Reserved words
  'assert', 'break', 'case', 'catch', 'class', 'const', 'continue', 'default',
  'do', 'else', 'enum', 'extends', 'false', 'final', 'finally', 'for', 'if',
  'in', 'is', 'new', 'null', 'rethrow', 'return', 'super', 'switch', 'this',
  'throw', 'true', 'try', 'var', 'void', 'while', 'with',
  // Built-in identifiers (cannot be used as type names or class members safely)
  'abstract', 'as', 'covariant', 'deferred', 'dynamic', 'export', 'extension',
  'external', 'factory', 'function', 'get', 'implements', 'import', 'interface',
  'late', 'library', 'mixin', 'operator', 'part', 'required', 'sealed', 'set',
  'show', 'static', 'typedef',
]);

// kebab-case upstream name -> safe snake_case Dart identifier.
export function toDartIdent(name) {
  let id = name.replace(/[^a-z0-9]+/g, '_').replace(/^_+|_+$/g, '');
  if (/^[0-9]/.test(id)) id = `icon_${id}`; // Dart identifiers can't start with a digit
  if (DART_RESERVED.has(id)) id = `icon_${id}`; // Avoid reserved words / built-in identifiers
  return id;
}

// Convert a Windows absolute path like "D:\foo\bar" to a MSYS/Git-Bash path "/d/foo/bar"
// so that git-bash's tar doesn't treat the drive letter as a hostname.
function toMsysPath(p) {
  // Only convert on Windows (drive-letter paths)
  return p.replace(/^([A-Za-z]):[\\\/]/, (_, d) => `/${d.toLowerCase()}/`).replace(/\\/g, '/');
}

// Convert backslashes to forward slashes — required for glob (used internally by fantasticon).
function fwdSlash(p) {
  return p.replace(/\\/g, '/');
}

// On Windows, execSync shell:true uses cmd.exe which can't run MSYS tar correctly.
// Detect Git Bash and use it explicitly for tar/unix commands so MSYS-style paths work.
const GIT_BASH = (() => {
  if (process.platform !== 'win32') return null;
  const candidates = [
    'C:\\Program Files\\Git\\usr\\bin\\bash.exe',
    'C:\\Program Files (x86)\\Git\\usr\\bin\\bash.exe',
    'D:\\laragon\\bin\\git\\bin\\bash.exe',
  ];
  return candidates.find(existsSync) || null;
})();

function bashExec(cmd, opts = {}) {
  if (GIT_BASH) {
    return execSync(`"${GIT_BASH}" -c ${JSON.stringify(cmd)}`, { ...opts, shell: false });
  }
  return execSync(cmd, { ...opts, shell: true });
}

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT = join(__dirname, '..');
const WORK = join(__dirname, '.work');
const RAW = join(WORK, 'raw');        // upstream svgs
const FIXED = join(WORK, 'fixed');    // stroke-expanded svgs
const FONT_OUT = join(WORK, 'font');  // fantasticon output
const FONTS_DIR = join(ROOT, 'fonts');

const REPO = 'Obra-Studio/obra-icons-mr';
const SVG_SUBPATH = 'packages/website/src/lib/svgs';

async function fresh(dir) {
  await rm(dir, { recursive: true, force: true });
  await mkdir(dir, { recursive: true });
}

// 1. Fetch upstream SVGs via tarball (contents API caps at 1000 entries).
async function fetchSvgs() {
  await fresh(RAW);
  const tar = join(WORK, 'repo.tar.gz');
  // Use cmd/default shell for gh (works fine on Windows cmd.exe).
  execSync(`gh api repos/${REPO}/tarball/HEAD > "${tar}"`, { stdio: 'inherit', shell: true });
  // Tarball top dir is like "Obra-Studio-obra-icons-mr-<sha>/". Extract only the svg subpath,
  // stripping the leading top-dir + subpath components so files land directly in RAW.
  const strip = 1 + SVG_SUBPATH.split('/').length; // top dir + subpath depth
  // Use MSYS-style paths so git-bash tar doesn't interpret "D:" as a hostname.
  const tarMsys = toMsysPath(tar);
  const rawMsys = toMsysPath(RAW);
  bashExec(
    `tar -xzf "${tarMsys}" -C "${rawMsys}" --strip-components=${strip} --wildcards "*/${SVG_SUBPATH}/*.svg"`,
    { stdio: 'inherit' }
  );
  const files = (await readdir(RAW)).filter((f) => f.endsWith('.svg'));
  if (files.length < 1000) {
    throw new Error(`Expected ~1047 svgs, got ${files.length}. Aborting.`);
  }
  console.log(`Fetched ${files.length} svgs.`);
}

// 2. Expand strokes to filled outlines (font glyphs need fills, not strokes).
async function expandStrokes() {
  await fresh(FIXED);
  await svgFixer(RAW, FIXED, { showProgressBar: true }).fix();
  console.log('Strokes expanded.');
}

// 3. Generate the TTF + codepoints map.
async function buildFont() {
  await fresh(FONT_OUT);
  // glob (used internally by fantasticon) requires forward slashes on Windows.
  const results = await generateFonts({
    name: 'ObraIcons',
    inputDir: fwdSlash(FIXED),
    outputDir: fwdSlash(FONT_OUT),
    fontTypes: ['ttf'],
    assetTypes: ['json'],
    normalize: true,
    fontHeight: 1000,
  });
  // Persist the font into the package.
  if (!existsSync(FONTS_DIR)) await mkdir(FONTS_DIR, { recursive: true });
  await cp(join(FONT_OUT, 'ObraIcons.ttf'), join(FONTS_DIR, 'ObraIcons.ttf'));
  // Persist the codepoint map for Task 3 codegen.
  await writeFile(join(WORK, 'codepoints.json'), JSON.stringify(results.codepoints, null, 2));
  console.log(`Font built with ${Object.keys(results.codepoints).length} glyphs.`);
  return results.codepoints;
}

export async function emitDart(codepoints) {
  const names = Object.keys(codepoints).sort(); // stable, name-sorted order
  const seen = new Set();
  const consts = [];
  const byName = [];
  const all = [];
  for (const name of names) {
    let ident = toDartIdent(name);
    if (seen.has(ident)) throw new Error(`Duplicate Dart identifier: ${ident} (from ${name})`);
    seen.add(ident);
    const hex = '0x' + codepoints[name].toString(16);
    consts.push(
      `  /// The \`${name}\` icon.\n` +
      `  static const IconData ${ident} = IconData(${hex}, fontFamily: 'ObraIcons', fontPackage: 'obra_icons');`
    );
    byName.push(`    '${name}': ${ident},`);
    all.push(`    ${ident},`);
  }
  const out =
`// GENERATED CODE - DO NOT MODIFY BY HAND
// Generated by tool/generate.mjs from Obra Icons (https://icons.obra.studio).
// ignore_for_file: constant_identifier_names

/// [Obra Icons](https://icons.obra.studio) as a Flutter icon font: ${names.length}
/// consistent UI icons exposed as [IconData] constants on [ObraIcons].
library;

import 'package:flutter/widgets.dart';

/// Obra Icons as Flutter [IconData] constants.
///
/// \`\`\`dart
/// Icon(ObraIcons.academic_cap, size: 24);
/// \`\`\`
class ObraIcons {
  ObraIcons._();

  /// The font family name for the bundled icon font.
  static const String fontFamily = 'ObraIcons';

  /// The package that ships the bundled icon font.
  static const String fontPackage = 'obra_icons';

${consts.join('\n')}

  /// Resolve an icon by its original Obra (kebab-case) name.
  static const Map<String, IconData> byName = <String, IconData>{
${byName.join('\n')}
  };

  /// All ${names.length} icons, for building pickers and galleries.
  static const List<IconData> all = <IconData>[
${all.join('\n')}
  ];
}
`;
  await writeFile(join(ROOT, 'lib', 'obra_icons.dart'), out);
  console.log(`Emitted lib/obra_icons.dart with ${names.length} icons.`);
}

async function main() {
  await mkdir(WORK, { recursive: true });
  await fetchSvgs();
  await expandStrokes();
  const codepoints = await buildFont();
  await emitDart(codepoints);
  console.log('Done.');
}

// Only run the full pipeline when executed directly (so this module can be
// imported, e.g. by tool/regen-docs.mjs, without fetching/building anything).
if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch((e) => { console.error(e); process.exit(1); });
}
