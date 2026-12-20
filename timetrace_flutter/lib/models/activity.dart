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
      activityId: map['activityId'] as int,
      title: map['title'] as String,
      categoryId: map['categoryId'] as int?,
      startTime: DateTime.parse(map['startTime'] as String),
      endTime: map['endTime'] == null
          ? null
          : DateTime.parse(map['endTime'] as String),
      durationMinutes: map['durationMinutes'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'activityId': activityId,
      'title': title,
      'categoryId': categoryId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationMinutes': durationMinutes,
    };
  }
}