import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/activity.dart';
import '../../models/category.dart' as goal_models;
import 'goal.dart';

enum GoalFilter { all, active, paused }

class GoalProvider extends ChangeNotifier {

  GoalProvider({
    required Future<List<Activity>> Function() loadActivities,
    required Future<List<goal_models.Category>> Function() loadCategories,
    Future<void> Function()? refreshSource,
    DateTime Function()? clock,
  })  : _loadActivities = loadActivities,
        _loadCategories = loadCategories,
        _refreshSource = refreshSource,
        _clock = clock ?? DateTime.now;

  static const _storageKey = 'goals_v1';

  final Future<List<Activity>> Function() _loadActivities;
  final Future<List<goal_models.Category>> Function()
    _loadCategories;
  final Future<void> Function()? _refreshSource;
  final DateTime Function() _clock;

  List<Goal> _goals = [];
  List<Activity> _activities = [];
  List<goal_models.Category> _categories = [];
  GoalFilter _filter = GoalFilter.all;
  bool _loaded = false;
  String? _error;

  bool get isLoading => !_loaded;
  String? get error => _error;
  GoalFilter get filter => _filter;
  List<Goal> get goals => List.unmodifiable(_goals);
  List<goal_models.Category> get categories => _categories;

  List<Goal> get visibleGoals {
    final list = _goals.where((g) {
      switch (_filter) {
        case GoalFilter.all:
          return true;
        case GoalFilter.active:
          return g.isActive;
        case GoalFilter.paused:
          return !g.isActive;
      }
    }).toList();
    list.sort((a, b) {
      if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  ({int active, int achieved, int overLimit}) get stats {
    var active = 0, achieved = 0, over = 0;
    for (final g in _goals.where((g) => g.isActive)) {
      active++;
      final s = progressFor(g).status;
      if (s == GoalStatus.achieved) achieved++;
      if (s == GoalStatus.exceeded) over++;
    }
    return (active: active, achieved: achieved, overLimit: over);
  }

  void setFilter(GoalFilter f) {
    _filter = f;
    notifyListeners();
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  GoalProgress progressFor(Goal g) => calculateProgress(g, _activities, _clock());

  String categoryName(int? id) {
    if (id == null) return 'All activities';
    for (final c in _categories) {
      if (c.categoryId == id) return c.name;
    }
    return 'Unknown category';
  }

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final loaded = <Goal>[];
        for (final item in jsonDecode(raw) as List) {
          try {
            loaded.add(Goal.fromJson(Map<String, dynamic>.from(item as Map)));
          
          } catch (_) {
              }
        }
        _goals = loaded;
      }
      await _loadData();
    } catch (e) {
      _error = 'Could not load data: $e';
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> refresh() async {
    try {
      await _refreshSource?.call();
      await _loadData();
      _error = null;
    } catch (e) {
      _error = 'Could not refresh data: $e';
    }
    notifyListeners();
  }

  Future<void> _loadData() async {
    _activities = await _loadActivities();
    _categories = await _loadCategories();
  }

  Future<String?> save(Goal goal) async {
    final others = _goals.where((g) => g.id != goal.id).toList();
    final error = validateGoal(goal, others: others, categories: _categories);
    if (error != null) return error;

    final updated = [..._goals];
    final i = updated.indexWhere((g) => g.id == goal.id);
    if (i == -1) {
      updated.add(goal);
    } else {
      updated[i] = goal;
    }
    return _persist(updated);
  }

  Future<String?> setActive(String id, bool active) async {
    final i = _goals.indexWhere((g) => g.id == id);
    if (i == -1) return 'Goal not found.';
    final goal = _goals[i].withActive(active);
    if (active) {
      final others = _goals.where((g) => g.id != id).toList();
      final error = validateGoal(goal, others: others, categories: _categories);
      if (error != null) return error;
    }
    return _persist([..._goals]..[i] = goal);
  }

  Future<String?> delete(String id) =>
      _persist(_goals.where((g) => g.id != id).toList());

  Future<String?> _persist(List<Goal> updated) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(updated.map((g) => g.toJson()).toList()),
      );
      _goals = updated;
      notifyListeners();
      return null;
    } catch (e) {
      return 'Could not save: $e';
    }
  }
}
