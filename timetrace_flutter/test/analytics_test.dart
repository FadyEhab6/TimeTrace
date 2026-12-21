import 'package:flutter_test/flutter_test.dart';
import 'package:timetrace_flutter/data/mock_activity_data_source.dart';
import 'package:timetrace_flutter/features/analytics/analytics_period.dart';
import 'package:timetrace_flutter/features/analytics/analytics_service.dart';
import 'package:timetrace_flutter/models/activity.dart';

void main() {

  final date = DateTime(2026, 12, 20);
  final day = AnalyticsDateRange.daily(date);

  // Hena bn3mel activity b nafs shakl
  // el data el gaya mn Android

  Activity session(int id, DateTime start, int seconds) {

    final end = start.add(Duration(seconds: seconds));

    return Activity.fromMap({
      '_id': id,
      'title': 'Study',
      'category_id': 1,
      'start_time': start.millisecondsSinceEpoch,
      'end_time': end.millisecondsSinceEpoch,
      'duration_seconds': seconds,
    });
  }

  group('Time and categories', () {

    // Bnet2aked en el seconds mesh btedee3
    // lama negama3 sessions so8ayara

    test('Two short sessions add up to one minute', () {

      final first = session(1, date, 30);

      final second = session(
        2,
        DateTime(2026, 12, 20, 9),
        30,
      );

      final summary = AnalyticsSummary(
        [first, second],
        day,
      );

      expect(summary.total, 60);
      expect(summary.byCategory[1], 60);
      expect(summary.sessions, 2);
    });

    // Bnegarrab el mock data el mawgoda fel project

    test('Count completed activities and calculate shares',
        () async {

      final data =
          await MockActivityDataSource().getActivities();

      final summary = AnalyticsSummary(data, day);

      // Reading lesa sha8ala
      // fa han7seb Study w Gaming bas

      expect(summary.sessions, 2);
      expect(summary.total, 12600);

      expect(summary.byCategory[1], 7200);
      expect(summary.byCategory[2], 5400);

      expect(summary.share(1), closeTo(0.5714, 0.0001));
      expect(summary.share(2), closeTo(0.4286, 0.0001));
    });

    // Law mafeesh activities man2semsh 3ala zero

    test('Empty day has no percentage baseline', () {

      final empty = AnalyticsSummary([], day);

      final current = AnalyticsSummary(
        [session(1, date, 60)],
        day,
      );

      expect(empty.share(1), 0);

      expect(current.changeFrom(empty), isNull);

      expect(empty.changeFrom(current), -100);
    });

    // Bn2aren 90 minutes b 60 minutes

    test('90 minutes compared with 60 is a 50% increase', () {

      final yesterday = day.previous(
        AnalyticsPeriod.daily,
      );

      final old = AnalyticsSummary(
        [session(1, yesterday.start, 3600)],
        yesterday,
      );

      final current = AnalyticsSummary(
        [session(2, date, 5400)],
        day,
      );

      expect(current.changeFrom(old), 50);
    });
  });

  group('Date filters and charts', () {

    // Sa3a abl nos el leil w sa3teen ba3do

    test('Split a session at midnight', () {

      final data = [
        session(
          1,
          DateTime(2026, 12, 19, 23),
          10800,
        ),
      ];

      final yesterday = day.previous(
        AnalyticsPeriod.daily,
      );

      expect(
        AnalyticsSummary(data, yesterday).total,
        3600,
      );

      expect(
        AnalyticsSummary(data, day).total,
        7200,
      );
    });

    // Bnet2aked en el esboo3 byebda el etneen
    // 7ata law el sana et8ayaret

    test('Week starts Monday even across New Year', () {

      final week = AnalyticsDateRange.weekly(
        DateTime(2027, 1, 1),
      );

      expect(week.start, DateTime(2026, 12, 28));

      expect(week.last, DateTime(2027, 1, 3));
    });

    // February fe sana kabesa

    test('Previous month includes leap day', () {

      final march = AnalyticsDateRange.monthly(
        DateTime(2024, 3, 5),
      );

      expect(
        march.previous(AnalyticsPeriod.monthly).days,
        29,
      );
    });




    // El custom range lazm ye7seb a5er youm kolo
    test('Custom range includes the last day', () {

      final range = AnalyticsDateRange.custom(
        DateTime(2026, 12, 18),
        date,
      );

      expect(range.days, 3);

      expect(range.end, DateTime(2026, 12, 21));

      expect(
        range.previous(AnalyticsPeriod.custom).days,
        3,
      );
    });

    // Law el start date ba3d el end date

    test('Reversed dates are rejected', () {

      expect(
        () => AnalyticsDateRange.custom(day.end, date),
        throwsArgumentError,
      );
    });

    // El activity bad2a 9:59 w bet5las 10:01
    // fa kol sa3a leha 60 seconds
    test('Hourly bars split time without losing seconds', () {

      final data = [
        session(
          1,
          DateTime(2026, 12, 20, 9, 59),
          120,
        ),
      ];

      final bars = makeBars(data, day);

      expect(bars[9].seconds, 60);
      expect(bars[10].seconds, 60);

      int total = 0;

      for (final bar in bars) {
        total += bar.seconds;
      }

      expect(total, 120);
    });
  });
}