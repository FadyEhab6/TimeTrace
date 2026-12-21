
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timetrace_flutter/main.dart';
import 'package:timetrace_flutter/data/activity_repository.dart';
import 'package:timetrace_flutter/features/goals/goal.dart';
import 'package:timetrace_flutter/features/analytics/analytics_dashboard.dart';
import 'package:timetrace_flutter/models/activity.dart';

// Bnegarrab el refresh b data betet8ayar mn 8eir ma ne7tag Android.
class ChangingRepository extends ActivityRepository {
  bool updated = false;
  @override
  Future<List<Activity>> getActivities() async {
    if (!updated) return [];
    return super.getActivities();
  }
}

void main() {
  Future<void> open(WidgetTester tester, ActivityRepository repository) async {
    await tester.pumpWidget(TimeTraceApp(repository: repository, demo: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Filters, shares, chart labels and custom picker', (
    tester,
  ) async {
    await open(tester, ActivityRepository());
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, '3h 30m');
    expect(find.textContaining('57.14%'), findsOneWidget);
    expect(find.text('Time by hour'), findsOneWidget);
    for (final label in ['Weekly', 'Monthly']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('Time by date'), findsOneWidget);
    }
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    Navigator.of(tester.element(find.byType(DateRangePickerDialog))).pop(
      DateTimeRange(start: DateTime(2026, 12, 19), end: DateTime(2026, 12, 19)),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, '0m');
    expect(find.text('No completed activities'), findsOneWidget);
  });

  testWidgets('Empty and refreshed dashboard', (tester) async {
    final repo = ChangingRepository();
    await open(tester, repo);
    expect(find.text('No completed activities'), findsOneWidget);
    repo.updated = true;
    await tester.tap(find.byTooltip('Refresh analytics'));
    await tester.pumpAndSettle();
    expect(find.textContaining('42.86%'), findsOneWidget);
  });

  testWidgets('Active goals, comparison, actual vs target and navigation', (
    tester,
  ) async {
    final goal = Goal(
      id: '1',
      name: 'Read',
      categoryId: 1,
      period: GoalPeriod.daily,
      type: GoalType.minimum,
      targetMinutes: 120,
      createdAt: DateTime(2026, 12, 1),
    );
    final max = Goal(
      id: '2',
      name: 'Play',
      categoryId: 2,
      period: GoalPeriod.weekly,
      type: GoalType.maximum,
      targetMinutes: 60,
      createdAt: DateTime(2026, 12, 1),
    );
    SharedPreferences.setMockInitialValues({
      'goals_v1': jsonEncode([goal.toJson(), max.toJson()]),
    });
    await open(tester, ActivityRepository());
    final scroll = find
        .descendant(
          of: find.byType(AnalyticsDashboard),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Choose comparison dates'),
      200,
      scrollable: scroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Choose comparison dates')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('No percentage baseline'), findsOneWidget);
    await tester.tap(find.text('Choose comparison dates'));
    await tester.pumpAndSettle();
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    Navigator.of(tester.element(find.byType(DateRangePickerDialog))).pop(
      DateTimeRange(start: DateTime(2026, 12, 20), end: DateTime(2026, 12, 20)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('No change (0.0%)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Manage goals'),
      180,
      scrollable: scroll,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Manage goals')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    expect(find.text('Achieved'), findsOneWidget);
    expect(find.text('Limit exceeded'), findsOneWidget);
    expect(find.text('2h / 2h'), findsOneWidget);
    await tester.tap(find.text('Manage goals'));
    await tester.pumpAndSettle();
    expect(find.text('New goal'), findsOneWidget);
  });

  testWidgets('Narrow phone shows the dashboard without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await open(tester, ActivityRepository());
    expect(find.text('Total tracked time'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
