import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:obra_icons/obra_icons.dart';

/// Minimal big-endian TrueType reader: maps a code point to a glyph id via the
/// `cmap` table and reports a glyph's outline length via `loca`. A length of 0
/// means a blank glyph (no contours) — exactly the failure the stroke-expansion
/// step in `tool/generate.mjs` can silently introduce.
class _Ttf {
  _Ttf(this._bytes) : _data = ByteData.sublistView(_bytes) {
    final numTables = _data.getUint16(4);
    for (var i = 0, p = 12; i < numTables; i++, p += 16) {
      final tag = String.fromCharCodes(_bytes.sublist(p, p + 4));
      _tableOffset[tag] = _data.getUint32(p + 8);
    }
    _indexToLocFormat = _data.getInt16(_req('head') + 50);
    _locaOff = _req('loca');
    _cmapOff = _req('cmap');
    _selectCmapSubtable();
  }

  final Uint8List _bytes;
  final ByteData _data;
  final Map<String, int> _tableOffset = {};
  late final int _indexToLocFormat;
  late final int _locaOff;
  late final int _cmapOff;
  late final int _format4Sub;

  int _req(String tag) {
    final off = _tableOffset[tag];
    if (off == null) throw StateError('Font is missing the `$tag` table.');
    return off;
  }

  void _selectCmapSubtable() {
    final numSub = _data.getUint16(_cmapOff + 2);
    int? chosen;
    for (var i = 0; i < numSub; i++) {
      final rec = _cmapOff + 4 + i * 8;
      final subOff = _cmapOff + _data.getUint32(rec + 4);
      if (_data.getUint16(subOff) == 4) chosen = subOff; // format 4 (BMP)
    }
    if (chosen == null) {
      throw StateError('No format-4 cmap subtable found.');
    }
    _format4Sub = chosen;
  }

  /// Glyph id for [cp], or 0 (.notdef) if unmapped.
  int glyphId(int cp) {
    final sub = _format4Sub;
    final segX2 = _data.getUint16(sub + 6);
    final endBase = sub + 14;
    final startBase = endBase + segX2 + 2; // + reservedPad
    final deltaBase = startBase + segX2;
    final rangeBase = deltaBase + segX2;
    for (var i = 0; i < segX2; i += 2) {
      if (cp <= _data.getUint16(endBase + i)) {
        if (cp < _data.getUint16(startBase + i)) return 0;
        final delta = _data.getInt16(deltaBase + i);
        final rangeOff = _data.getUint16(rangeBase + i);
        if (rangeOff == 0) return (cp + delta) & 0xFFFF;
        final addr = rangeBase +
            i +
            rangeOff +
            (cp - _data.getUint16(startBase + i)) * 2;
        final g = _data.getUint16(addr);
        return g == 0 ? 0 : (g + delta) & 0xFFFF;
      }
    }
    return 0;
  }

  int _glyphOffset(int gid) => _indexToLocFormat == 0
      ? _data.getUint16(_locaOff + gid * 2) * 2
      : _data.getUint32(_locaOff + gid * 4);

  /// Byte length of the glyph's outline; 0 means an empty (blank) glyph.
  int outlineLength(int gid) => _glyphOffset(gid + 1) - _glyphOffset(gid);
}

void main() {
  test('every icon code point maps to a non-empty glyph in the TTF', () {
    final file = File('fonts/ObraIcons.ttf');
    expect(file.existsSync(), isTrue, reason: 'fonts/ObraIcons.ttf is missing');
    final ttf = _Ttf(file.readAsBytesSync());

    final unmapped = <String>[];
    final blank = <String>[];
    ObraIcons.byName.forEach((name, icon) {
      final gid = ttf.glyphId(icon.codePoint);
      if (gid == 0) {
        unmapped.add(name);
      } else if (ttf.outlineLength(gid) == 0) {
        blank.add(name);
      }
    });

    expect(
      unmapped,
      isEmpty,
      reason: 'no glyph in the font for: ${unmapped.take(10).join(', ')}',
    );
    expect(
      blank,
      isEmpty,
      reason: 'blank (contour-less) glyphs for: ${blank.take(10).join(', ')}',
    );
  });
}
