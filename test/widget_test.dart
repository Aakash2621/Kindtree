import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kintree/main.dart';

void main() {
  testWidgets('App should start and display kintree logo', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('kintree'), findsOneWidget);
  });

  testWidgets('App should display search bar', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('App should display bottom navigation', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Foreroom'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
