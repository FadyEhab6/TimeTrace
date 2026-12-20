
import '../models/activity.dart';
import '../models/category.dart';
import 'activity_data_source.dart';
import 'mock_activity_data_source.dart';
import 'native_activity_data_source.dart';

class ActivityRepository {
  final ActivityDataSource _dataSource;

    ActivityRepository.withNativeData()
    : _dataSource = NativeActivityDataSource();
    
  ActivityRepository()
      : _dataSource = MockActivityDataSource();

  ActivityRepository.withDataSource(
      ActivityDataSource dataSource)
      : _dataSource = dataSource;

  Future<List<Activity>> getActivities() {
    return _dataSource.getActivities();
  }

  Future<List<Category>> getCategories() {
    return _dataSource.getCategories();
  }

  Future<Activity?> getActivityById(int activityId) async {
    List<Activity> activities =
        await _dataSource.getActivities();

    for (Activity activity in activities) {
      if (activity.activityId == activityId) {
        return activity;
      }
    }

    return null;
  }

  Future<void> refresh() {
    return _dataSource.refresh();
  }
}
