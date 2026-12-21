import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timetrace_flutter/models/activity.dart';
import 'package:timetrace_flutter/models/category.dart';
import 'package:timetrace_flutter/features/goals/goal.dart';
import 'package:timetrace_flutter/features/goals/goal_provider.dart';

void main() {
  final now = DateTime(2026, 12, 20, 15); 

  Activity act(int id, int? cat, DateTime s, DateTime? e) => Activity(
        activityId: id,
        title: 'a$id',
        categoryId: cat,
        startTime: s,
        endTime: e,
        durationMinutes: e == null ? 0 : e.difference(s).inMinutes,
      );

  final activities = [
    act(1, 1, DateTime(2026, 12, 20, 9), DateTime(2026, 12, 20, 11)),
    act(2, 2, DateTime(2026, 12, 20, 12), DateTime(2026, 12, 20, 12, 30)), 
    act(3, 1, DateTime(2026, 12, 19, 10), DateTime(2026, 12, 19, 11)), 
    act(4, 1, DateTime(2026, 12, 13, 10), DateTime(2026, 12, 13, 11)), 
    act(5, 2, DateTime(2026, 12, 19, 23, 30), DateTime(2026, 12, 20, 0, 30)), 
    act(6, 1, DateTime(2026, 12, 20, 14), null), // running -> ignored
    act(7, null, DateTime(2026, 12, 20, 13), DateTime(2026, 12, 20, 13, 30)),
  ];
  final categories = [
    Category(categoryId: 1, name: 'Work'),
    Category(categoryId: 2, name: 'Study'),
  ];

  GoalProvider makeProvider() => GoalProvider(
        loadActivities: () async => activities,
        loadCategories: () async => categories,
        clock: () => now,
      );

  Goal goal({
    String id = 'g',
    GoalType type = GoalType.minimum,
    GoalPeriod period = GoalPeriod.daily,
    int target = 120,
    int? cat,
    bool active = true,
  }) =>
      Goal(
        id: id,
        categoryId: cat,
        period: period,
        type: type,
        targetMinutes: target,
        isActive: active,
        createdAt: DateTime(2026, 12, 1),
      );

  group('progress', () {
    test('period ranges', () {
      final d = periodRange(GoalPeriod.daily, now);
      expect(d.start, DateTime(2026, 12, 20));
      expect(d.end, DateTime(2026, 12, 21));
      final w = periodRange(GoalPeriod.weekly, now);
      expect(w.start, DateTime(2026, 12, 14)); 
      expect(w.end, DateTime(2026, 12, 21));
    });

    test('daily all: clips midnight, ignores running timer', () {
      expect(calculateProgress(goal(), activities, now).trackedMinutes, 210);
    });

    test('weekly excludes previous week', () {
      final p = calculateProgress(goal(period: GoalPeriod.weekly), activities, now);
      expect(p.trackedMinutes, 300);
    });

    test('category filter', () {
      expect(calculateProgress(goal(cat: 1), activities, now).trackedMinutes, 120);
      expect(calculateProgress(goal(cat: 2), activities, now).trackedMinutes, 60);
    });

    test('statuses', () {
      GoalStatus s(GoalType t, int target) =>
          calculateProgress(goal(type: t, target: target), activities, now).status;
      expect(s(GoalType.minimum, 300), GoalStatus.inProgress);
      expect(s(GoalType.minimum, 120), GoalStatus.achieved);
      expect(s(GoalType.maximum, 600), GoalStatus.withinLimit);
      expect(s(GoalType.maximum, 210), GoalStatus.nearLimit);
      expect(s(GoalType.maximum, 120), GoalStatus.exceeded);
    });
  });

  group('validation', () {
    String? v(Goal g, [List<Goal> others = const []]) =>
        validateGoal(g, others: others, categories: categories);

    test('target limits', () {
      expect(v(goal(target: 0)), isNotNull);
      expect(v(goal(target: 1441)), isNotNull);
      expect(v(goal(target: 1441, period: GoalPeriod.weekly)), isNull);
    });

    test('unknown category', () => expect(v(goal(cat: 99)), isNotNull));

    test('duplicate active goal rejected, paused one allowed', () {
      expect(v(goal(), [goal(id: 'x')]), isNotNull);
      expect(v(goal(), [goal(id: 'x', active: false)]), isNull);
    });

    test('minimum cannot exceed maximum', () {
      final max = goal(id: 'x', type: GoalType.maximum, target: 60);
      expect(v(goal(target: 120), [max]), isNotNull);
      expect(v(goal(target: 30), [max]), isNull);
    });
  });

  group('provider', () {
    late GoalProvider p;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      p = makeProvider();
      await p.init();
    });

    test('create, persist and reload', () async {
      expect(await p.save(goal()), isNull);
      final reloaded = makeProvider();
      await reloaded.init();
      expect(reloaded.goals, hasLength(1));
    });

    test('invalid goal is rejected', () async {
      expect(await p.save(goal(target: 0)), isNotNull);
      expect(p.goals, isEmpty);
    });

    test('edit replaces by id', () async {
      await p.save(goal());
      await p.save(goal(target: 90));
      expect(p.goals.single.targetMinutes, 90);
    });

    test('pause, filter, activate, delete', () async {
      await p.save(goal());
      expect(await p.setActive('g', false), isNull);
      p.setFilter(GoalFilter.active);
      expect(p.visibleGoals, isEmpty);
      p.setFilter(GoalFilter.paused);
      expect(p.visibleGoals, hasLength(1));
      expect(await p.setActive('g', true), isNull);
      await p.delete('g');
      expect(p.goals, isEmpty);
    });

    test('progress comes from the repository data', () async {
      await p.save(goal(target: 30));
      // Hena bn7seb kol el activities beta3et el youm
      // 120 + 30 + 30 + 30 = 210 minutes
      expect(p.progressFor(p.goals.single).trackedMinutes, 210);
      expect(p.stats.achieved, 1);
    });
  });
}
