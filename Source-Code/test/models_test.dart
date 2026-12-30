import 'package:dogparksnear/models/clausewise_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ContractTopic serializes and restores cleanly', () {
    final topic = ContractTopic(
      id: 'housing',
      title: 'Housing & Leases',
      summary: 'Know your rights before you sign.',
      description: 'Plain-language lessons on renting.',
      iconName: 'home_work',
      order: 1,
      tags: const ['lease', 'tenant'],
      lessonIds: const ['lease-basics'],
      nextStepIds: const ['request-repair'],
      isFeatured: true,
    );

    final restored = ContractTopic.fromJson(topic.toJson());

    expect(restored.toJson(), topic.toJson());
    expect(restored.isFeatured, isTrue);
  });

  test('EducationalLesson serializes and restores cleanly', () {
    final lesson = EducationalLesson(
      id: 'lesson-1',
      topicId: 'housing',
      title: 'Reading a Lease',
      summary: 'Spot important clauses.',
      content: 'Full lesson content.',
      estimatedMinutes: 12,
      difficulty: DifficultyLevel.intermediate,
      order: 2,
      keyTakeaways: const ['Check notice periods'],
      clauseExampleIds: const ['clause-1'],
      nextStepIds: const ['step-1'],
    );

    final restored = EducationalLesson.fromJson(lesson.toJson());

    expect(restored.toJson(), lesson.toJson());
    expect(restored.difficulty, DifficultyLevel.intermediate);
  });

  test('ClauseExample parses breakdown and red-flag indicators', () {
    final example = ClauseExample.fromJson({
      'id': 'clause-1',
      'title': 'Entry without notice',
      'topic_id': 'housing',
      'clause_text': 'Landlord may enter at any time.',
      'plain_language_summary': 'Unlimited access.',
      'plain_language_breakdown': [
        {
          'clauseText': 'at any time',
          'plainLanguageMeaning': 'No advance notice is required.',
          'whyItMatters': 'You may not know when someone will enter.',
        },
        'No stated purpose for entry.',
      ],
      'red_flag_indicators': [
        {
          'label': 'No notice',
          'description': 'Entry can happen without warning.',
          'severity': 'high',
        },
        'No entry purpose',
      ],
    });

    expect(example.plainLanguageBreakdown, hasLength(2));
    expect(
      example.plainLanguageBreakdown.first.plainLanguageMeaning,
      'No advance notice is required.',
    );
    expect(example.redFlags, hasLength(2));
    expect(example.redFlags.first.severity, RedFlagSeverity.high);
    expect(example.redFlagLabels, contains('No notice'));
    expect(example.hasRedFlags, isTrue);

    final restored = ClauseExample.fromJson(example.toJson());
    expect(restored.toJson(), example.toJson());
  });

  test('LawfulNextStep serializes and restores cleanly', () {
    final step = LawfulNextStep(
      id: 'request-repair',
      topicId: 'housing',
      title: 'Send a written repair request',
      description: 'Keep proof of delivery.',
      order: 2,
      timeframe: 'Within 3 days',
      resources: const ['local housing authority'],
      warning: 'Get advice before withholding rent.',
      isOptional: false,
    );

    expect(LawfulNextStep.fromJson(step.toJson()).toJson(), step.toJson());
  });

  test('PracticeScenario serializes and restores cleanly', () {
    final scenario = PracticeScenario(
      id: 'scenario-1',
      topicId: 'housing',
      clauseExampleId: 'clause-1',
      title: 'Spot the notice concern',
      context: 'Residential lease',
      clauseText: 'Landlord may enter at any time.',
      question: 'What is the concern?',
      options: const ['Notice period', 'Rent amount'],
      correctOptionIndex: 0,
      explanation: 'Entry requires reasonable notice.',
      difficulty: DifficultyLevel.advanced,
      estimatedMinutes: 5,
      redFlags: const [
        RedFlagIndicator(label: 'No notice', severity: RedFlagSeverity.high),
      ],
    );

    final restored = PracticeScenario.fromJson(scenario.toJson());
    expect(restored.toJson(), scenario.toJson());
    expect(restored.isCorrectOption(0), isTrue);
    expect(restored.isCorrectOption(1), isFalse);
  });

  test('LearningLogEntry serializes and restores cleanly', () {
    final entry = LearningLogEntry(
      id: 'log-1',
      entryType: LearningLogEntryType.lessonCompleted,
      title: 'Contracts: The Basics',
      occurredAt: DateTime(2026, 12, 30, 10, 30),
      lessonId: 'lesson-1',
      topicId: 'foundations',
      notes: 'Key terms matter.',
      durationMinutes: 18,
      score: 0.9,
    );

    final restored = LearningLogEntry.fromJson(entry.toJson());
    expect(restored.toJson(), entry.toJson());
    expect(restored.entryType, LearningLogEntryType.lessonCompleted);
    expect(restored.occurredAt, entry.occurredAt);
  });
}
