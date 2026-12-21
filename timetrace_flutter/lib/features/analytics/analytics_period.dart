enum AnalyticsPeriod {
  daily,
  weekly,
  monthly,
  custom,
}

// Hena bn5aly el date yebda mn awel el youm
// mn 8eir sa3at aw minutes

DateTime midnight(DateTime date, [int offset = 0]) {
  return DateTime(
    date.year,
    date.month,
    date.day + offset,
  );
}

class AnalyticsDateRange {
  final DateTime start;
  final DateTime end;

  AnalyticsDateRange(this.start, this.end) {
    if (!end.isAfter(start)) {
      throw ArgumentError('Invalid date range');
    }
  }

  // Bn7seb youm wa7ed mn 12 bel leil
  // le 12 bel leil tany youm

  factory AnalyticsDateRange.daily(DateTime date) {
    return AnalyticsDateRange(
      midnight(date),
      midnight(date, 1),
    );
  }

  // El esboo3 byebda el etneen zy el goals

  factory AnalyticsDateRange.weekly(DateTime date) {

    final monday = midnight(
      date,
      DateTime.monday - date.weekday,
    );

    return AnalyticsDateRange(
      monday,
      midnight(monday, 7),
    );
  }

  // Mn awel youm fel shahr
  // le awel youm fel shahr elly ba3do

  factory AnalyticsDateRange.monthly(DateTime date) {
    return AnalyticsDateRange(
      DateTime(date.year, date.month, 1),
      DateTime(date.year, date.month + 1, 1),
    );
  }

  // El user ye5tar el start wel end
  // w bn7seb a5er youm kolo

  factory AnalyticsDateRange.custom(
    DateTime first,
    DateTime last,
  ) {
    return AnalyticsDateRange(
      midnight(first),
      midnight(last, 1),
    );
  }

  // A5er youm fel period el ma5tara

  DateTime get last {
    return midnight(end, -1);
  }

  // Bn7seb 3adad el ayam ben el taree5een

  int get days {

    final firstDay = DateTime.utc(
      start.year,
      start.month,
      start.day,
    );

    final lastDay = DateTime.utc(
      end.year,
      end.month,
      end.day,
    );

    return lastDay.difference(firstDay).inDays;
  }

  // Hena bngeeb el period elly fatet
  // 3ashan ne3mel comparison ba3den

  AnalyticsDateRange previous(AnalyticsPeriod period) {

    if (period == AnalyticsPeriod.monthly) {
      return AnalyticsDateRange.monthly(
        midnight(start, -1),
      );
    }

    return AnalyticsDateRange(
      midnight(start, -days),
      start,
    );
  }
}