import '../models/activity.dart';
import '../models/category.dart';
import '../services/native_bridge.dart';
import 'activity_data_source.dart';

class NativeActivityDataSource implements ActivityDataSource {
  final NativeBridge _nativeBridge;

  NativeActivityDataSource()
      : _nativeBridge = NativeBridge();

  @override
  Future<List<Activity>> getActivities() async {
    List<Map<String, dynamic>> activityMaps =
        await _nativeBridge.getActivities();

    return activityMaps.map((activityMap) {
      return Activity.fromMap(activityMap);
    }).toList();
  }

  @override
  Future<List<Category>> getCategories() async {
    List<Map<String, dynamic>> categoryMaps =
        await _nativeBridge.getCategories();

    return categoryMaps.map((categoryMap) {
      return Category.fromMap(categoryMap);
    }).toList();
  }

  @override
  Future<void> refresh() async {
    // The next data request will fetch fresh data from Android.
  }
}