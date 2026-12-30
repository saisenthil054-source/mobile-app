import 'json_parsing.dart';

class ContractTopic {
  const ContractTopic({
    required this.id,
    required this.title,
    required this.summary,
    this.description = '',
    this.iconName = 'balance',
    this.order = 0,
    this.tags = const [],
    this.lessonIds = const [],
    this.nextStepIds = const [],
    this.isFeatured = false,
  });

  final String id;
  final String title;
  final String summary;
  final String description;
  final String iconName;
  final int order;
  final List<String> tags;
  final List<String> lessonIds;
  final List<String> nextStepIds;
  final bool isFeatured;

  factory ContractTopic.fromJson(Map<String, dynamic> json) {
    final summary = JsonParsing.string(json['summary']);
    return ContractTopic(
      id: JsonParsing.string(json['id']),
      title: JsonParsing.string(json['title']),
      summary: summary,
      description: JsonParsing.string(
        json['description'] ?? json['overview'],
        fallback: summary,
      ),
      iconName: JsonParsing.string(
        json['iconName'] ?? json['icon_name'] ?? json['icon'],
        fallback: 'balance',
      ),
      order: JsonParsing.integer(json['order']),
      tags: JsonParsing.stringList(json['tags']),
      lessonIds: JsonParsing.stringList(
        json['lessonIds'] ?? json['lesson_ids'],
      ),
      nextStepIds: JsonParsing.stringList(
        json['nextStepIds'] ?? json['next_step_ids'],
      ),
      isFeatured: JsonParsing.boolean(
        json['isFeatured'] ?? json['is_featured'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'description': description,
      'iconName': iconName,
      'order': order,
      'tags': List<String>.from(tags),
      'lessonIds': List<String>.from(lessonIds),
      'nextStepIds': List<String>.from(nextStepIds),
      'isFeatured': isFeatured,
    };
  }

  ContractTopic copyWith({
    String? id,
    String? title,
    String? summary,
    String? description,
    String? iconName,
    int? order,
    List<String>? tags,
    List<String>? lessonIds,
    List<String>? nextStepIds,
    bool? isFeatured,
  }) {
    return ContractTopic(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      order: order ?? this.order,
      tags: tags ?? this.tags,
      lessonIds: lessonIds ?? this.lessonIds,
      nextStepIds: nextStepIds ?? this.nextStepIds,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }
}
