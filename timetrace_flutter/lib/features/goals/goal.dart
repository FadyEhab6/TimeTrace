import 'dart:math' as math;

import '../../models/activity.dart';
import '../../models/category.dart';

enum GoalPeriod { daily, weekly }

enum GoalType { minimum, maximum }

enum GoalStatus { inProgress, achieved, withinLimit, nearLimit, exceeded }

const int weekStartsOn = DateTime.monday;

String formatMinutes(int minutes) {
  if (minutes <= 0) return '0m';
  final h = minutes ~/ 60, m = minutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}


class Goal {
  const Goal({
    required this.id,
    this.name,
    this.categoryId, 
    required this.period,
    required this.type,
    required this.targetMinutes,
    this.isActive = true,
    required this.createdAt,
  });

  final String id;
  final String? name;
  final int? categoryId;
  final GoalPeriod period;
  final GoalType type;
  final int targetMinutes;
  final bool isActive;
  final DateTime createdAt;

  String get typeLabel => type == GoalType.minimum ? 'At least' : 'At most';
  String get periodLabel => period == GoalPeriod.daily ? 'per day' : 'per week';

  String get title {
    final n = name?.trim();
    if (n != null && n.isNotEmpty) return n;
    return '$typeLabel ${formatMinutes(targetMinutes)} $periodLabel';
  }

  Goal withActive(bool value) => Goal(
        id: id,
        name: name,
        categoryId: categoryId,
        period: period,
        type: type,
        targetMinutes: targetMinutes,
        isActive: value,
        createdAt: createdAt,
      );

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
        id: j['id'] as String,
        name: j['name'] as String?,
        categoryId: (j['categoryId'] as num?)?.toInt(),
        period: GoalPeriod.values.byName(j['period'] as String),
        type: GoalType.values.byName(j['type'] as String),
        targetMinutes: (j['targetMinutes'] as num).toInt(),
        isActive: j['isActive'] as bool? ?? true,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        'period': period.name,
        'type': type.name,
        'targetMinutes': targetMinutes,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
      };
}


class GoalProgress {
  const GoalProgress(this.trackedMinutes, this.targetMinutes, this.status, [this.extraSeconds = 0]);

  final int trackedMinutes;
  final int targetMinutes;
  final GoalStatus status;
  final int extraSeconds;
  int get actualSeconds => trackedMinutes * 60 + extraSeconds;

  double get ratio => targetMinutes <= 0 ? 0 : trackedMinutes / targetMinutes;
  double get barValue => ratio.clamp(0.0, 1.0).toDouble();
  int get remainingMinutes => math.max(0, targetMinutes - trackedMinutes);
  int get overMinutes => math.max(0, trackedMinutes - targetMinutes);
}

({DateTime start, DateTime end}) periodRange(
  GoalPeriod period,
  DateTime now, {
  int weekStart = weekStartsOn,
}) {
  if (period == GoalPeriod.daily) {
    return (
      start: DateTime(now.year, now.month, now.day),
      end: DateTime(now.year, now.month, now.day + 1),
    );
  }
  final back = (now.weekday - weekStart + 7) % 7;
  final start = DateTime(now.year, now.month, now.day - back);
  return (start: start, end: DateTime(start.year, start.month, start.day + 7));
}

GoalProgress calculateProgress(Goal goal, List<Activity> activities, DateTime now) {
  final range = periodRange(goal.period, now);
  var seconds = 0;
  for (final a in activities) {
    final end = a.endTime;
    if (end == null) continue;
    if (goal.categoryId != null && a.categoryId != goal.categoryId) continue;
    final start = a.startTime.isBefore(range.start) ? range.start : a.startTime;
    final clippedEnd = end.isAfter(range.end) ? range.end : end;
    if (clippedEnd.isAfter(start)) seconds += clippedEnd.difference(start).inSeconds;
  }
  final tracked = seconds ~/ 60;
  final target = goal.targetMinutes;

  GoalStatus status;
  if (goal.type == GoalType.minimum) {
    status = tracked >= target ? GoalStatus.achieved : GoalStatus.inProgress;
  } else if (tracked > target) {
    status = GoalStatus.exceeded;
  } else if (tracked >= target * 0.8) {
    status = GoalStatus.nearLimit;
  } else {
    status = GoalStatus.withinLimit;
  }
  return GoalProgress(tracked, target, status, seconds % 60);
}

String? validateGoal(
  Goal goal, {
  required List<Goal> others,
  required List<Category> categories,
}) {
  final limit = goal.period == GoalPeriod.daily ? 24 * 60 : 7 * 24 * 60;
  if (goal.targetMinutes <= 0) return 'Please set a time greater than 0.';
  if (goal.targetMinutes > limit) {
    return 'A ${goal.period == GoalPeriod.daily ? 'daily' : 'weekly'} goal '
        'can be at most ${formatMinutes(limit)}.';
  }
  if (goal.categoryId != null &&
      !categories.any((c) => c.categoryId == goal.categoryId)) {
    return 'This category no longer exists. Please pick another one.';
  }
  if (!goal.isActive) return null;

  for (final o in others) {
    if (!o.isActive || o.period != goal.period || o.categoryId != goal.categoryId) {
      continue;
    }
    if (o.type == goal.type) {
      return 'You already have an active "${o.title}" goal for this. '
          'Edit it or pause it first.';
    }
    final min = goal.type == GoalType.minimum ? goal : o;
    final max = goal.type == GoalType.maximum ? goal : o;
    if (min.targetMinutes > max.targetMinutes) {
      return 'The minimum (${formatMinutes(min.targetMinutes)}) can\'t be '
          'higher than the maximum (${formatMinutes(max.targetMinutes)}).';
    }
  }
  return null;
}
