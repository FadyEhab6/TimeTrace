
import 'package:flutter_test/flutter_test.dart';
import 'package:timetrace_flutter/main.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('TimeTrace app displays activity screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TimeTraceApp());

    expect(find.text('TimeTrace'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Your Activities'), findsOneWidget);
    expect(find.text('3 activities • 2 categories'), findsOneWidget);
    expect(find.text('Studying'), findsOneWidget);
    expect(find.text('Gaming'), findsOneWidget);
  });
}
