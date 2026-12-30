import 'json_parsing.dart';
import 'model_enums.dart';

class ClauseBreakdownPoint {
  const ClauseBreakdownPoint({
    required this.clauseText,
    required this.plainLanguageMeaning,
    this.whyItMatters = '',
  });

  final String clauseText;
  final String plainLanguageMeaning;
  final String whyItMatters;

  factory ClauseBreakdownPoint.fromJson(Map<String, dynamic> json) {
    return ClauseBreakdownPoint(
      clauseText: JsonParsing.string(
        json['clauseText'] ??
            json['clause_text'] ??
            json['text'] ??
            json['excerpt'],
      ),
      plainLanguageMeaning: JsonParsing.string(
        json['plainLanguageMeaning'] ??
            json['plain_language_meaning'] ??
            json['plainLanguage'] ??
            json['plain_language'] ??
            json['meaning'] ??
            json['explanation'],
      ),
      whyItMatters: JsonParsing.string(
        json['whyItMatters'] ?? json['why_it_matters'] ?? json['note'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clauseText': clauseText,
      'plainLanguageMeaning': plainLanguageMeaning,
      'whyItMatters': whyItMatters,
    };
  }

  ClauseBreakdownPoint copyWith({
    String? clauseText,
    String? plainLanguageMeaning,
    String? whyItMatters,
  }) {
    return ClauseBreakdownPoint(
      clauseText: clauseText ?? this.clauseText,
      plainLanguageMeaning: plainLanguageMeaning ?? this.plainLanguageMeaning,
      whyItMatters: whyItMatters ?? this.whyItMatters,
    );
  }
}

class RedFlagIndicator {
  const RedFlagIndicator({
    required this.label,
    this.description = '',
    this.severity = RedFlagSeverity.medium,
  });

  final String label;
  final String description;
  final RedFlagSeverity severity;

  factory RedFlagIndicator.fromJson(Map<String, dynamic> json) {
    return RedFlagIndicator(
      label: JsonParsing.string(json['label'] ?? json['title']),
      description: JsonParsing.string(
        json['description'] ?? json['explanation'] ?? json['detail'],
      ),
      severity: JsonParsing.enumValue(
        RedFlagSeverity.values,
        json['severity'],
        RedFlagSeverity.medium,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'description': description,
      'severity': severity.name,
    };
  }

  RedFlagIndicator copyWith({
    String? label,
    String? description,
    RedFlagSeverity? severity,
  }) {
    return RedFlagIndicator(
      label: label ?? this.label,
      description: description ?? this.description,
      severity: severity ?? this.severity,
    );
  }
}

class ClauseExample {
  const ClauseExample({
    required this.id,
    required this.title,
    required this.clauseText,
    this.topicId = '',
    this.lessonId,
    this.context = '',
    this.sourceLabel = '',
    this.plainLanguageSummary = '',
    this.plainLanguageBreakdown = const [],
    this.redFlags = const [],
  });

  final String id;
  final String title;
  final String clauseText;
  final String topicId;
  final String? lessonId;
  final String context;
  final String sourceLabel;
  final String plainLanguageSummary;
  final List<ClauseBreakdownPoint> plainLanguageBreakdown;
  final List<RedFlagIndicator> redFlags;

  List<RedFlagIndicator> get redFlagIndicators => redFlags;

  List<String> get redFlagLabels =>
      redFlags.map((flag) => flag.label).toList(growable: false);

  bool get hasRedFlags => redFlags.isNotEmpty;

  factory ClauseExample.fromJson(Map<String, dynamic> json) {
    final breakdownRaw =
        json['plainLanguageBreakdown'] ??
        json['plain_language_breakdown'] ??
        json['breakdown'] ??
        json['plainLanguage'] ??
        json['plain_language'];
    final redFlagsRaw =
        json['redFlags'] ??
        json['red_flags'] ??
        json['redFlagIndicators'] ??
        json['red_flag_indicators'];

    return ClauseExample(
      id: JsonParsing.string(json['id']),
      title: JsonParsing.string(json['title']),
      clauseText: JsonParsing.string(
        json['clauseText'] ?? json['clause_text'] ?? json['clause'],
      ),
      topicId: JsonParsing.string(json['topicId'] ?? json['topic_id']),
      lessonId: JsonParsing.nullableString(
        json['lessonId'] ?? json['lesson_id'],
      ),
      context: JsonParsing.string(json['context']),
      sourceLabel: JsonParsing.string(
        json['sourceLabel'] ?? json['source_label'] ?? json['source'],
      ),
      plainLanguageSummary: JsonParsing.string(
        json['plainLanguageSummary'] ??
            json['plain_language_summary'] ??
            json['plainLanguageExplanation'] ??
            json['plain_language_explanation'] ??
            (breakdownRaw is String ? breakdownRaw : null),
      ),
      plainLanguageBreakdown: _parseBreakdown(breakdownRaw),
      redFlags: _parseRedFlags(redFlagsRaw),
    );
  }

  static List<ClauseBreakdownPoint> _parseBreakdown(Object? raw) {
    if (raw is List) {
      return raw
          .map((item) {
            if (item is Map) {
              return ClauseBreakdownPoint.fromJson(
                Map<String, dynamic>.from(item),
              );
            }
            return ClauseBreakdownPoint(
              clauseText: '',
              plainLanguageMeaning: JsonParsing.string(item),
            );
          })
          .toList(growable: false);
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return [
        ClauseBreakdownPoint(clauseText: '', plainLanguageMeaning: raw.trim()),
      ];
    }
    return const [];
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
      'title': title,
      'clauseText': clauseText,
      'topicId': topicId,
      'lessonId': lessonId,
      'context': context,
      'sourceLabel': sourceLabel,
      'plainLanguageSummary': plainLanguageSummary,
      'plainLanguageBreakdown': plainLanguageBreakdown
          .map((point) => point.toJson())
          .toList(growable: false),
      'redFlags': redFlags.map((flag) => flag.toJson()).toList(growable: false),
    };
  }

  ClauseExample copyWith({
    String? id,
    String? title,
    String? clauseText,
    String? topicId,
    String? lessonId,
    String? context,
    String? sourceLabel,
    String? plainLanguageSummary,
    List<ClauseBreakdownPoint>? plainLanguageBreakdown,
    List<RedFlagIndicator>? redFlags,
  }) {
    return ClauseExample(
      id: id ?? this.id,
      title: title ?? this.title,
      clauseText: clauseText ?? this.clauseText,
      topicId: topicId ?? this.topicId,
      lessonId: lessonId ?? this.lessonId,
      context: context ?? this.context,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      plainLanguageSummary: plainLanguageSummary ?? this.plainLanguageSummary,
      plainLanguageBreakdown:
          plainLanguageBreakdown ?? this.plainLanguageBreakdown,
      redFlags: redFlags ?? this.redFlags,
    );
  }
}
