
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timetrace_flutter/data/activity_repository.dart';
import 'package:timetrace_flutter/main.dart';

void main() {
  // Bnegarrab el taree2 mn el channel le7ad el dashboard b nafs keys beta3et Android.
  testWidgets('Native repository keeps partial minutes through the UI', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    const channel = MethodChannel('com.timetrace/data');
    final messenger = tester.binding.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getCategories') {
        return [
          {'_id': 5, 'name': 'Reading'},
        ];
      }
      if (call.method != 'getActivities') throw MissingPluginException();
      final start = DateTime(2026, 12, 20, 10).millisecondsSinceEpoch;
      return [
        for (int i = 0; i < 2; i++)
          {
            '_id': i + 1,
            'title': 'Book',
            'category_id': 5,
            'start_time': start + i * 60000,
            'end_time': start + i * 60000 + 31000,
            'duration_seconds': 31,
          },
      ];
    });
    await tester.pumpWidget(
      TimeTraceApp(repository: ActivityRepository.withNativeData(), demo: true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('1m 2s · 100.00%'), findsOneWidget);
  });
}
