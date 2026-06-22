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
      expect(entry.key, matches(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$')),
          reason: '${entry.key} is not kebab-case');
      expect(codepoints.add(entry.value.codePoint), isTrue,
          reason: 'duplicate codepoint for ${entry.key}');
    }
  });

  test('constants carry the package font metadata', () {
    const icon = ObraIcons.academic_cap;
    expect(icon.fontFamily, 'ObraIcons');
    expect(icon.fontPackage, 'obra_icons');
  });

  testWidgets('renders an Icon without throwing', (tester) async {
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: Icon(ObraIcons.academic_cap),
    ));
    expect(find.byType(Icon), findsOneWidget);
  });
}
