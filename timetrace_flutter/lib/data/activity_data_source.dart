
import '../models/activity.dart';
import '../models/category.dart';

abstract class ActivityDataSource {
  Future<List<Activity>> getActivities();

  Future<List<Category>> getCategories();

  Future<void> refresh();
}
