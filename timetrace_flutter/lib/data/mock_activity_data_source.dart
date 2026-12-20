
import 'activity_data_source.dart';
import '../models/activity.dart';
import '../models/category.dart';

class MockActivityDataSource implements ActivityDataSource {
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

  @override
  Future<List<Activity>> getActivities() async {
    return List.unmodifiable(_activities);
  }

  @override
  Future<List<Category>> getCategories() async {
    return List.unmodifiable(_categories);
  }

  @override
  Future<void> refresh() async {
    // Mock data does not need refreshing.
  }
}
