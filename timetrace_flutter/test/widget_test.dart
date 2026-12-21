import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timetrace_flutter/main.dart';
import 'package:timetrace_flutter/data/activity_repository.dart';

void main() {
  testWidgets('TimeTrace app displays activity screen',
      (WidgetTester tester) async {

    // Bn3mel mock lel storage 3ashan el test
    // yeshta8al mn 8eir mobile

    SharedPreferences.setMockInitialValues({});

    final repository = ActivityRepository();

    await tester.pumpWidget(
      TimeTraceApp(repository: repository),
    );

    expect(find.text('TimeTrace'), findsOneWidget);

    expect(
      find.byType(CircularProgressIndicator),
      findsOneWidget,
    );

    // Bnestana el data te5las loading

    await tester.pumpAndSettle();

    expect(find.text('Your Activities'), findsOneWidget);
  });
}