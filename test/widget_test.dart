import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('smoke: базовый виджет строится', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Travel Tracker')),
        ),
      ),
    );

    expect(find.text('Travel Tracker'), findsOneWidget);
  });
}
