import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelpilot_ai/app/app.dart';
import 'package:reelpilot_ai/screens/result_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppLanguageStore.load();
    HistoryStore.items.value = [];
  });

  testWidgets('ReelPilot AI app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ReelPilotApp());
    await tester.pumpAndSettle();

    expect(find.text('Create scroll-stopping\nshort videos with AI'), findsOneWidget);
    expect(find.text('New Generation'), findsOneWidget);
    expect(find.text('Popular niches'), findsOneWidget);
    expect(find.text('Beauty'), findsOneWidget);
    expect(find.text('Fitness'), findsOneWidget);
  });

  testWidgets('Create page opens dynamic result page', (WidgetTester tester) async {
    await tester.pumpWidget(const ReelPilotApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('New Generation'));
    await tester.pumpAndSettle();

    expect(find.text('New Generation'), findsOneWidget);
    expect(find.text('What is your video about?'), findsOneWidget);

    await tester.enterText(
      find.byType(EditableText).first,
      'coffee shop promo',
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Generate Script'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate Script'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Generation Result'), findsOneWidget);
    expect(find.textContaining('coffee shop promo'), findsWidgets);
    expect(find.text('Copy'), findsWidgets);
  });
}
