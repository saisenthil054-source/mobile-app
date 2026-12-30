import 'json_parsing.dart';
import 'model_enums.dart';

class LearningLogEntry {
  const LearningLogEntry({
    required this.id,
    required this.entryType,
    required this.title,
    required this.occurredAt,
    this.lessonId,
    this.scenarioId,
    this.topicId,
    this.notes = '',
    this.durationMinutes = 0,
    this.score,
    this.isCompleted = true,
  });

  final String id;
  final LearningLogEntryType entryType;
  final String title;
  final DateTime occurredAt;
  final String? lessonId;
  final String? scenarioId;
  final String? topicId;
  final String notes;
  final int durationMinutes;
  final double? score;
  final bool isCompleted;

  factory LearningLogEntry.fromJson(Map<String, dynamic> json) {
    final lessonId = JsonParsing.nullableString(
      json['lessonId'] ?? json['lesson_id'],
    );
    final scenarioId = JsonParsing.nullableString(
      json['scenarioId'] ?? json['scenario_id'],
    );
    final fallbackType = lessonId != null
        ? LearningLogEntryType.lessonCompleted
        : scenarioId != null
        ? LearningLogEntryType.practiceCompleted
        : LearningLogEntryType.reflection;

    return LearningLogEntry(
      id: JsonParsing.string(json['id']),
      entryType: JsonParsing.enumValue(
        LearningLogEntryType.values,
        json['entryType'] ??
            json['entry_type'] ??
            json['type'] ??
            json['activityType'] ??
            json['activity_type'],
        fallbackType,
      ),
      title: JsonParsing.string(json['title'] ?? json['label']),
      occurredAt:
          JsonParsing.dateTime(
            json['occurredAt'] ??
                json['occurred_at'] ??
                json['completedAt'] ??
                json['completed_at'] ??
                json['createdAt'] ??
                json['created_at'] ??
                json['timestamp'] ??
                json['date'],
          ) ??
          DateTime.now(),
      lessonId: lessonId,
      scenarioId: scenarioId,
      topicId: JsonParsing.nullableString(json['topicId'] ?? json['topic_id']),
      notes: JsonParsing.string(
        json['notes'] ?? json['reflection'] ?? json['note'],
      ),
      durationMinutes: JsonParsing.integer(
        json['durationMinutes'] ?? json['duration_minutes'] ?? json['minutes'],
      ),
      score: JsonParsing.nullableNumber(json['score']),
      isCompleted: JsonParsing.boolean(
        json['isCompleted'] ?? json['is_completed'] ?? json['completed'],
        fallback: true,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'entryType': entryType.name,
      'title': title,
      'occurredAt': occurredAt.toIso8601String(),
      'lessonId': lessonId,
      'scenarioId': scenarioId,
      'topicId': topicId,
      'notes': notes,
      'durationMinutes': durationMinutes,
      'score': score,
      'isCompleted': isCompleted,
    };
  }

  LearningLogEntry copyWith({
    String? id,
    LearningLogEntryType? entryType,
    String? title,
    DateTime? occurredAt,
    String? lessonId,
    String? scenarioId,
    String? topicId,
    String? notes,
    int? durationMinutes,
    double? score,
    bool? isCompleted,
  }) {
    return LearningLogEntry(
      id: id ?? this.id,
      entryType: entryType ?? this.entryType,
      title: title ?? this.title,
      occurredAt: occurredAt ?? this.occurredAt,
      lessonId: lessonId ?? this.lessonId,
      scenarioId: scenarioId ?? this.scenarioId,
      topicId: topicId ?? this.topicId,
      notes: notes ?? this.notes,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      score: score ?? this.score,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
