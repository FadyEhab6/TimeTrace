
import '../models/activity.dart';
import '../models/category.dart';

class ActivityRepository {
  final List<Activity> _activities = [
    Activity(
      activityId: 1,
      title: 'Studying',
      categoryId: 1,
      startTime: DateTime(2026, 12, 20, 10, 0),
      endTime: DateTime(2026, 12, 20, 12, 0),
      durationMinutes: 120,
    ),
    Activity(
      activityId: 2,
      title: 'Gaming',
      categoryId: 2,
      startTime: DateTime(2026, 12, 20, 14, 0),
      endTime: DateTime(2026, 12, 20, 15, 30),
      durationMinutes: 90,
    ),
    Activity(
      activityId: 3,
      title: 'Reading',
      categoryId: 1,
      startTime: DateTime(2026, 12, 20, 17, 0),
      endTime: null,
      durationMinutes: 0,
    ),
  ];

  final List<Category> _categories = [
    Category(categoryId: 1, name: 'Study'),
    Category(categoryId: 2, name: 'Entertainment'),
  ];

  Future<List<Activity>> getActivities() async {
    return List.unmodifiable(_activities);
  }

  Future<List<Category>> getCategories() async {
    return List.unmodifiable(_categories);
  }

  Future<Activity?> getActivityById(int activityId) async {
    for (Activity activity in _activities) {
      if (activity.activityId == activityId) {
        return activity;
      }
    }

    return null;
  }

  Future<void> refresh() async {
    // Mock data is stored locally for now.
    // Later, this will fetch fresh data from Android.
  }
}