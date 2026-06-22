import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:obra_icons_example/main.dart';

void main() {
  testWidgets('Gallery renders icon count in app bar', (WidgetTester tester) async {
    await tester.pumpWidget(const GalleryApp());

    // The app bar title includes the icon count.
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is Text && widget.data!.startsWith('Obra Icons ('),
      ),
      findsOneWidget,
    );
  });
}
