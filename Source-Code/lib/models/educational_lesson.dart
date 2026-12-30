import 'json_parsing.dart';
import 'model_enums.dart';

class EducationalLesson {
  const EducationalLesson({
    required this.id,
    required this.topicId,
    required this.title,
    required this.summary,
    this.content = '',
    this.estimatedMinutes = 0,
    this.difficulty = DifficultyLevel.beginner,
    this.order = 0,
    this.keyTakeaways = const [],
    this.clauseExampleIds = const [],
    this.nextStepIds = const [],
    this.isPublished = true,
  });

  final String id;
  final String topicId;
  final String title;
  final String summary;
  final String content;
  final int estimatedMinutes;
  final DifficultyLevel difficulty;
  final int order;
  final List<String> keyTakeaways;
  final List<String> clauseExampleIds;
  final List<String> nextStepIds;
  final bool isPublished;

  factory EducationalLesson.fromJson(Map<String, dynamic> json) {
    final summary = JsonParsing.string(json['summary']);
    return EducationalLesson(
      id: JsonParsing.string(json['id']),
      topicId: JsonParsing.string(json['topicId'] ?? json['topic_id']),
      title: JsonParsing.string(json['title']),
      summary: summary,
      content: JsonParsing.string(
        json['content'] ?? json['body'],
        fallback: summary,
      ),
      estimatedMinutes: JsonParsing.integer(
        json['estimatedMinutes'] ??
            json['estimated_minutes'] ??
            json['durationMinutes'] ??
            json['duration_minutes'],
      ),
      difficulty: JsonParsing.enumValue(
        DifficultyLevel.values,
        json['difficulty'],
        DifficultyLevel.beginner,
      ),
      order: JsonParsing.integer(json['order']),
      keyTakeaways: JsonParsing.stringList(
        json['keyTakeaways'] ?? json['key_takeaways'],
      ),
      clauseExampleIds: JsonParsing.stringList(
        json['clauseExampleIds'] ??
            json['clause_example_ids'] ??
            json['clauseIds'] ??
            json['clause_ids'],
      ),
      nextStepIds: JsonParsing.stringList(
        json['nextStepIds'] ?? json['next_step_ids'],
      ),
      isPublished: JsonParsing.boolean(
        json['isPublished'] ?? json['is_published'],
        fallback: true,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topicId': topicId,
      'title': title,
      'summary': summary,
      'content': content,
      'estimatedMinutes': estimatedMinutes,
      'difficulty': difficulty.name,
      'order': order,
      'keyTakeaways': List<String>.from(keyTakeaways),
      'clauseExampleIds': List<String>.from(clauseExampleIds),
      'nextStepIds': List<String>.from(nextStepIds),
      'isPublished': isPublished,
    };
  }

  EducationalLesson copyWith({
    String? id,
    String? topicId,
    String? title,
    String? summary,
    String? content,
    int? estimatedMinutes,
    DifficultyLevel? difficulty,
    int? order,
    List<String>? keyTakeaways,
    List<String>? clauseExampleIds,
    List<String>? nextStepIds,
    bool? isPublished,
  }) {
    return EducationalLesson(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      content: content ?? this.content,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      difficulty: difficulty ?? this.difficulty,
      order: order ?? this.order,
      keyTakeaways: keyTakeaways ?? this.keyTakeaways,
      clauseExampleIds: clauseExampleIds ?? this.clauseExampleIds,
      nextStepIds: nextStepIds ?? this.nextStepIds,
      isPublished: isPublished ?? this.isPublished,
    );
  }
}
