// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nextlook/app.dart';

void main() {
  testWidgets('shows the transformation home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    expect(find.text('Before & After AI'), findsOneWidget);
    expect(find.text('Room Renovation'), findsOneWidget);
    expect(find.text('Hairstyle Change'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Empty Land -> House'), 300);
    await tester.pumpAndSettle();
    expect(find.text('Empty Land -> House'), findsOneWidget);
    expect(find.text('Garden Landscaping'), findsOneWidget);
  });
}
