import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uanfilmsf/main.dart';

void main() {
  testWidgets('UanFilms app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const UanFilmsApp());

    // Verify that the app loads without crashing.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
