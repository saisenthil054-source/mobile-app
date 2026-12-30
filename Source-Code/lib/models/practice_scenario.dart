import 'clause_example.dart';
import 'json_parsing.dart';
import 'model_enums.dart';

class PracticeScenario {
  const PracticeScenario({
    required this.id,
    required this.title,
    required this.clauseText,
    required this.question,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
    this.topicId = '',
    this.clauseExampleId,
    this.context = '',
    this.difficulty = DifficultyLevel.beginner,
    this.estimatedMinutes = 0,
    this.redFlags = const [],
  });

  final String id;
  final String topicId;
  final String? clauseExampleId;
  final String title;
  final String context;
  final String clauseText;
  final String question;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;
  final DifficultyLevel difficulty;
  final int estimatedMinutes;
  final List<RedFlagIndicator> redFlags;

  bool isCorrectOption(int index) => index == correctOptionIndex;

  List<String> get redFlagLabels =>
      redFlags.map((flag) => flag.label).toList(growable: false);

  factory PracticeScenario.fromJson(Map<String, dynamic> json) {
    final optionsRaw = json['options'] ?? json['choices'] ?? const [];
    final options = optionsRaw is List
        ? optionsRaw.map(_parseOption).toList(growable: false)
        : const <String>[];

    return PracticeScenario(
      id: JsonParsing.string(json['id']),
      topicId: JsonParsing.string(json['topicId'] ?? json['topic_id']),
      clauseExampleId: JsonParsing.nullableString(
        json['clauseExampleId'] ??
            json['clause_example_id'] ??
            json['clauseId'] ??
            json['clause_id'],
      ),
      title: JsonParsing.string(json['title']),
      context: JsonParsing.string(json['context'] ?? json['scenario']),
      clauseText: JsonParsing.string(
        json['clauseText'] ?? json['clause_text'] ?? json['clause'],
      ),
      question: JsonParsing.string(json['question'] ?? json['prompt']),
      options: options,
      correctOptionIndex: JsonParsing.integer(
        json['correctOptionIndex'] ??
            json['correct_option_index'] ??
            json['correctIndex'] ??
            json['correct_index'] ??
            json['answerIndex'] ??
            json['answer_index'],
      ),
      explanation: JsonParsing.string(json['explanation'] ?? json['feedback']),
      difficulty: JsonParsing.enumValue(
        DifficultyLevel.values,
        json['difficulty'],
        DifficultyLevel.beginner,
      ),
      estimatedMinutes: JsonParsing.integer(
        json['estimatedMinutes'] ??
            json['estimated_minutes'] ??
            json['durationMinutes'] ??
            json['duration_minutes'],
      ),
      redFlags: _parseRedFlags(
        json['redFlags'] ??
            json['red_flags'] ??
            json['redFlagIndicators'] ??
            json['red_flag_indicators'],
      ),
    );
  }

  static String _parseOption(Object? raw) {
    if (raw is Map) {
      return JsonParsing.string(
        raw['text'] ?? raw['label'] ?? raw['value'] ?? raw['option'],
      );
    }
    return JsonParsing.string(raw);
  }

  static List<RedFlagIndicator> _parseRedFlags(Object? raw) {
    if (raw is List) {
      return raw
          .map((item) {
            if (item is Map) {
              return RedFlagIndicator.fromJson(Map<String, dynamic>.from(item));
            }
            return RedFlagIndicator(label: JsonParsing.string(item));
          })
          .toList(growable: false);
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return [RedFlagIndicator(label: raw.trim())];
    }
    return const [];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topicId': topicId,
      'clauseExampleId': clauseExampleId,
      'title': title,
      'context': context,
      'clauseText': clauseText,
      'question': question,
      'options': List<String>.from(options),
      'correctOptionIndex': correctOptionIndex,
      'explanation': explanation,
      'difficulty': difficulty.name,
      'estimatedMinutes': estimatedMinutes,
      'redFlags': redFlags.map((flag) => flag.toJson()).toList(growable: false),
    };
  }

  PracticeScenario copyWith({
    String? id,
    String? topicId,
    String? clauseExampleId,
    String? title,
    String? context,
    String? clauseText,
    String? question,
    List<String>? options,
    int? correctOptionIndex,
    String? explanation,
    DifficultyLevel? difficulty,
    int? estimatedMinutes,
    List<RedFlagIndicator>? redFlags,
  }) {
    return PracticeScenario(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      clauseExampleId: clauseExampleId ?? this.clauseExampleId,
      title: title ?? this.title,
      context: context ?? this.context,
      clauseText: clauseText ?? this.clauseText,
      question: question ?? this.question,
      options: options ?? this.options,
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      explanation: explanation ?? this.explanation,
      difficulty: difficulty ?? this.difficulty,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      redFlags: redFlags ?? this.redFlags,
    );
  }
}
