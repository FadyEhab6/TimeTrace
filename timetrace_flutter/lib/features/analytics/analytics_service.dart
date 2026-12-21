import '../../models/activity.dart';
import '../../models/tracked_time.dart';
import 'analytics_period.dart';

class AnalyticsSummary {

  int total = 0;
  int sessions = 0;

  final byCategory = <int?, int>{};

  // Hena bnlef 3ala kol el activities
  // w bngama3 el wa2t beta3 kol category

  AnalyticsSummary(
    List<Activity> data,
    AnalyticsDateRange range,
  ) {

    for (final activity in data) {

      final seconds = trackedSeconds(
        activity,
        range.start,
        range.end,
      );

      // Law el activity bara el period
      // aw lesa makhlsetsh hn3adeha

      if (seconds == 0) {
        continue;
      }

      final id = activity.categoryId;

      total += seconds;
      sessions++;

      // Law el category mawgooda hnzawed 3aleha
      // law awel mara hn7otha fel map

      if (byCategory.containsKey(id)) {
        byCategory[id] = byCategory[id]! + seconds;
      } else {
        byCategory[id] = seconds;
      }
    }
  }

  // Bn7seb nesbet kol category mn el total

  double share(int? id) {

    if (total == 0) {
      return 0;
    }

    final categoryTime = byCategory[id] ?? 0;

    return categoryTime / total;
  }

  // Bn2aren el period el 7aleya
  // bel period elly el user e5tarha

  double? changeFrom(AnalyticsSummary old) {

    if (old.total == 0) {
      return null;
    }

    final difference = total - old.total;

    return (difference / old.total) * 100;
  }
}

// Kol bar fel chart hayb2a leh
// start time w end time w duration

class TimeBar {

  final DateTime start;
  final DateTime end;
  final int seconds;

  TimeBar(
    this.start,
    this.end,
    this.seconds,
  );
}

// Hena bngehaz el data elly han3redha fel chart

List<TimeBar> makeBars(
  List<Activity> data,
  AnalyticsDateRange range,
) {

  final bars = <TimeBar>[];

  // Law el user e5tar fatra kebira
  // bngama3 aktar mn youm fel bar el wa7ed

  final daysPerBar = (range.days / 31).ceil();

  var start = range.start;

  while (start.isBefore(range.end)) {

    DateTime end;



    // Law youm wa7ed hn3red kol sa3a lewa7daha
    if (range.days == 1) {

      end = start.add(
        const Duration(hours: 1),
      );

    } else {

      end = midnight(start, daysPerBar);



    }

    // 3ashan a5er bar may3adesh
    // el end date elly el user e5tarha

    if (end.isAfter(range.end)) {
      end = range.end;
    }

    int seconds = 0;

    for (final activity in data) {

      seconds += trackedSeconds(
        activity,
        start,
        end,
      );
    }

    bars.add(
      TimeBar(start, end, seconds),
    );

    start = end;
  }

  return bars;
}

