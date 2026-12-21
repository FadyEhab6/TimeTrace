import 'activity.dart';

// Hena bn7seb el wa2t elly el user 2adah
// gwa el period elly howa e5tarha

int trackedSeconds(
  Activity activity,
  DateTime from,
  DateTime until,
) {
  final start = activity.startTime;
  final end = activity.endTime;

  // Law el activity lesa sha8ala aw el data 8alat

  if (end == null ||
      !end.isAfter(start) ||
      activity.title.trim().isEmpty) {
    return 0;
  }

  // Law el activity bara el period el ma5tara

  if (!end.isAfter(from) || !start.isBefore(until)) {
    return 0;
  }

  final span = end.difference(start).inMilliseconds;
  final saved = activity.durationSeconds;

  if (saved <= 0 || saved * 1000 > span) {
    return 0;
  }

  // Law el user 3amel pause aw el activity
  // da5la fe yomeen bn7seb el goz2 el matloob bas

  int elapsed(DateTime point) {

    if (!point.isAfter(start)) {
      return 0;
    }

    if (!point.isBefore(end)) {
      return saved;
    }

    final passed = point.difference(start).inMilliseconds;

    final ratio = passed / span;

    return (saved * ratio).round();
  }

  return elapsed(until) - elapsed(from);
}

// Hena bn7awel el seconds le shakl
// el user ye2dar ye2rah bsohola

String durationText(int seconds) {

  final hours = seconds ~/ 3600;
  final minutes = (seconds ~/ 60) % 60;
  final remainingSeconds = seconds % 60;

  final parts = <String>[];

  if (hours > 0) {
    parts.add('${hours}h');
  }

  if (minutes > 0) {
    parts.add('${minutes}m');
  }

  if (remainingSeconds > 0) {
    parts.add('${remainingSeconds}s');
  }

  if (parts.isEmpty) {
    return '0m';
  }

  return parts.join(' ');
}