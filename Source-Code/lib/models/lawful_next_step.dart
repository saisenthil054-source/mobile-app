import 'json_parsing.dart';

class LawfulNextStep {
  const LawfulNextStep({
    required this.id,
    required this.title,
    required this.description,
    this.topicId = '',
    this.order = 0,
    this.timeframe = '',
    this.resources = const [],
    this.warning = '',
    this.isOptional = false,
  });

  final String id;
  final String topicId;
  final String title;
  final String description;
  final int order;
  final String timeframe;
  final List<String> resources;
  final String warning;
  final bool isOptional;

  factory LawfulNextStep.fromJson(Map<String, dynamic> json) {
    return LawfulNextStep(
      id: JsonParsing.string(json['id']),
      topicId: JsonParsing.string(json['topicId'] ?? json['topic_id']),
      title: JsonParsing.string(json['title'] ?? json['action']),
      description: JsonParsing.string(
        json['description'] ?? json['details'] ?? json['detail'],
      ),
      order: JsonParsing.integer(json['order']),
      timeframe: JsonParsing.string(
        json['timeframe'] ?? json['timeFrame'] ?? json['time_frame'],
      ),
      resources: JsonParsing.stringList(
        json['resources'] ?? json['links'] ?? json['resourceLinks'],
      ),
      warning: JsonParsing.string(
        json['warning'] ?? json['caveat'] ?? json['caution'],
      ),
      isOptional: JsonParsing.boolean(
        json['isOptional'] ?? json['is_optional'] ?? json['optional'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topicId': topicId,
      'title': title,
      'description': description,
      'order': order,
      'timeframe': timeframe,
      'resources': List<String>.from(resources),
      'warning': warning,
      'isOptional': isOptional,
    };
  }

  LawfulNextStep copyWith({
    String? id,
    String? topicId,
    String? title,
    String? description,
    int? order,
    String? timeframe,
    List<String>? resources,
    String? warning,
    bool? isOptional,
  }) {
    return LawfulNextStep(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      title: title ?? this.title,
      description: description ?? this.description,
      order: order ?? this.order,
      timeframe: timeframe ?? this.timeframe,
      resources: resources ?? this.resources,
      warning: warning ?? this.warning,
      isOptional: isOptional ?? this.isOptional,
    );
  }
}
