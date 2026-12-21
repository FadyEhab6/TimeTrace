
class Activity {
  final int activityId;
  final String title;
  final int? categoryId;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationMinutes;

  Activity({
    required this.activityId,
    required this.title,
    this.categoryId,
    required this.startTime,
    this.endTime,
    required this.durationMinutes,
  });

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      activityId: map['_id'] as int,
      title: map['title'] as String,
      categoryId: map['category_id'] as int?,
      startTime: DateTime.fromMillisecondsSinceEpoch(
        map['start_time'] as int,
      ),
      endTime: map['end_time'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              map['end_time'] as int,
            ),
      durationMinutes: (map['duration_seconds'] as int) ~/ 60,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      '_id': activityId,
      'title': title,
      'category_id': categoryId,
      'start_time': startTime.millisecondsSinceEpoch,
      'end_time': endTime?.millisecondsSinceEpoch,
      'duration_seconds': durationMinutes * 60,
    };
  }
}
