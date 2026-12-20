second commit pt.2 widget_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:timetrace_flutter/main.dart';
import 'package:timetrace_flutter/data/activity_repository.dart';

void main() {
  testWidgets('TimeTrace app displays activity screen',
      (WidgetTester tester) async {
    final repository = ActivityRepository();

    await tester.pumpWidget(
      TimeTraceApp(repository: repository),
    );

    expect(find.text('TimeTrace'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Your Activities'), findsOneWidget);
  });
}
