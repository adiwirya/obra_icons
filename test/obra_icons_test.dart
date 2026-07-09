import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obra_icons/obra_icons.dart';

void main() {
  test('ships a substantial icon set', () {
    expect(ObraIcons.all.length, greaterThan(1000));
  });

  test('byName count matches all count', () {
    expect(ObraIcons.byName.length, ObraIcons.all.length);
  });

  test('byName keys are kebab-case and values are unique codepoints', () {
    final codepoints = <int>{};
    for (final entry in ObraIcons.byName.entries) {
      expect(
        entry.key,
        matches(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$')),
        reason: '${entry.key} is not kebab-case',
      );
      expect(
        codepoints.add(entry.value.codePoint),
        isTrue,
        reason: 'duplicate codepoint for ${entry.key}',
      );
    }
  });

  test('constants carry the package font metadata', () {
    const icon = ObraIcons.academic_cap;
    expect(icon.fontFamily, 'ObraIcons');
    expect(icon.fontPackage, 'obra_icons');
  });

  test('names list mirrors byName keys in order', () {
    expect(ObraIcons.names, ObraIcons.byName.keys.toList());
    expect(ObraIcons.names.length, ObraIcons.all.length);
  });

  group('nameOf / byCodePoint', () {
    test('round-trips every icon back to its original name', () {
      for (final entry in ObraIcons.byName.entries) {
        expect(ObraIcons.nameOf(entry.value), entry.key);
      }
    });

    test('returns null for an icon outside the set', () {
      const stranger = IconData(0x1, fontFamily: 'ObraIcons');
      expect(ObraIcons.nameOf(stranger), isNull);
    });

    test('byCodePoint covers the whole set', () {
      expect(ObraIcons.byCodePoint.length, ObraIcons.all.length);
    });
  });

  group('reservedRemap', () {
    test('maps reserved-word names to their `icon_`-prefixed constants', () {
      expect(ObraIcons.reservedRemap['export'], 'icon_export');
      expect(ObraIcons.reservedRemap['function'], 'icon_function');
      expect(ObraIcons.reservedRemap['switch'], 'icon_switch');
    });

    test('original names survive in byName, mapped to the same IconData', () {
      expect(ObraIcons.byName['export'], ObraIcons.icon_export);
      expect(ObraIcons.byName['function'], ObraIcons.icon_function);
      expect(ObraIcons.byName['switch'], ObraIcons.icon_switch);
    });
  });

  group('RTL mirroring', () {
    test('directional icons mirror in RTL', () {
      for (final icon in <IconData>[
        ObraIcons.arrow_left,
        ObraIcons.arrow_right,
        ObraIcons.chevron_left,
        ObraIcons.chevron_right,
        ObraIcons.caret_left,
        ObraIcons.circle_arrow_right,
        ObraIcons.log_in,
        ObraIcons.send,
        ObraIcons.backspace,
      ]) {
        expect(icon.matchTextDirection, isTrue);
      }
    });

    test('absolute-direction icons do not mirror', () {
      for (final icon in <IconData>[
        ObraIcons.arrow_up,
        ObraIcons.fork_left,
        ObraIcons.align_text_left,
        ObraIcons.mouse_left_click,
        ObraIcons.next,
        ObraIcons.academic_cap,
      ]) {
        expect(icon.matchTextDirection, isFalse);
      }
    });
  });

  test('shipped codepoints match tool/codepoints.json lock', () {
    // Guards against codepoint drift between releases: an icon must keep its
    // codepoint so upgrading the package never silently swaps a glyph.
    final lockFile = File('tool/codepoints.json');
    expect(
      lockFile.existsSync(),
      isTrue,
      reason: 'codepoint lock missing at tool/codepoints.json',
    );
    final lock = (jsonDecode(lockFile.readAsStringSync()) as Map)
        .map((k, v) => MapEntry(k as String, v as int));

    expect(
      ObraIcons.byName.length,
      lock.length,
      reason: 'lock and shipped set differ in size',
    );
    for (final entry in ObraIcons.byName.entries) {
      expect(
        entry.value.codePoint,
        lock[entry.key],
        reason: 'codepoint drift for ${entry.key}',
      );
    }
  });

  testWidgets('renders an Icon without throwing', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Icon(ObraIcons.academic_cap),
      ),
    );
    expect(find.byType(Icon), findsOneWidget);
  });
}
