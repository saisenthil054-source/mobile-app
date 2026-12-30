import 'package:dogparksnear/models/clausewise_models.dart';
import 'package:dogparksnear/services/local_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<LocalStorageService> _createService() async {
  final preferences = await SharedPreferences.getInstance();
  return LocalStorageService(preferences);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalStorageService.resetInstanceForTesting();
  });

  test('persists and clamps user progress across instances', () async {
    final service = await _createService();

    await service.updateUserProgress('contracts-basics', 0.75);
    await service.updateUserProgress('consumer-refunds', 2);

    final reloaded = await _createService();
    final progress = await reloaded.getUserProgress();

    expect(progress['contracts-basics'], 0.75);
    expect(progress['consumer-refunds'], 1.0);
    expect(await reloaded.getUserProgressFor('contracts-basics'), 0.75);
    expect(await reloaded.getUserProgressFor('missing'), 0);

    await reloaded.removeUserProgress('contracts-basics');
    expect(await reloaded.getUserProgressFor('contracts-basics'), 0);
  });

  test('persists completed lesson ids', () async {
    final service = await _createService();

    await service.markLessonCompleted('contracts-basics');
    await service.markLessonCompleted('tenant-rights');
    await service.markLessonCompleted('tenant-rights', completed: false);

    final reloaded = await _createService();
    expect(await reloaded.getCompletedLessonIds(), {'contracts-basics'});
    expect(await reloaded.isLessonCompleted('contracts-basics'), isTrue);
    expect(await reloaded.isLessonCompleted('tenant-rights'), isFalse);

    await reloaded.setCompletedLessonIds([
      'starting-a-job',
      'consumer-refunds',
    ]);
    expect(await reloaded.getCompletedLessonIds(), {
      'starting-a-job',
      'consumer-refunds',
    });
  });

  test('persists toggled bookmarked clauses', () async {
    final service = await _createService();

    expect(await service.toggleBookmarkedClause('notice-window'), isTrue);
    expect(await service.isClauseBookmarked('notice-window'), isTrue);

    final reloaded = await _createService();
    expect(await reloaded.getBookmarkedClauseIds(), {'notice-window'});

    await reloaded.setClauseBookmarked('late-fee', bookmarked: true);
    expect(await reloaded.getBookmarkedClauseIds(), {
      'notice-window',
      'late-fee',
    });

    expect(await reloaded.toggleBookmarkedClause('notice-window'), isFalse);
    expect(await reloaded.getBookmarkedClauseIds(), {'late-fee'});
  });

  test('persists guidance checklist states', () async {
    final service = await _createService();

    await service.setChecklistState('renting', ['0', '2']);
    expect(await service.getChecklistState('renting'), {'0', '2'});

    expect(await service.toggleChecklistItem('renting', '3'), isTrue);
    expect(await service.toggleChecklistItem('renting', '0'), isFalse);

    final reloaded = await _createService();
    final states = await reloaded.getChecklistStates();
    expect(states['renting'], {'2', '3'});

    await reloaded.clearChecklistState('renting');
    expect(await reloaded.getChecklistState('renting'), isEmpty);
    expect(await reloaded.getChecklistStates(), isNot(contains('renting')));
  });

  test('persists journal entries and reflections', () async {
    final service = await _createService();

    final older = LearningLogEntry(
      id: 'entry-older',
      entryType: LearningLogEntryType.lessonCompleted,
      title: 'Contracts: The Basics',
      occurredAt: DateTime(2026, 1, 1),
      lessonId: 'contracts-basics',
      notes: 'Finished the intro lesson.',
    );
    final newer = LearningLogEntry(
      id: 'entry-newer',
      entryType: LearningLogEntryType.practiceCompleted,
      title: 'Notice window exercise',
      occurredAt: DateTime(2026, 1, 2),
      scenarioId: 'notice-window',
      score: 1,
    );

    await service.addJournalEntry(older);
    await service.addJournalEntry(newer);
    final reflection = await service.addReflection(
      '  Keep deadlines in one calendar.  ',
      occurredAt: DateTime(2026, 1, 3),
    );

    final reloaded = await _createService();
    final entries = await reloaded.getJournalEntries();

    expect(entries.map((entry) => entry.id).toList(), [
      reflection.id,
      'entry-newer',
      'entry-older',
    ]);
    expect(entries.first.entryType, LearningLogEntryType.reflection);
    expect(entries.first.notes, 'Keep deadlines in one calendar.');

    final updatedOlder = older.copyWith(notes: 'Updated notes');
    await reloaded.upsertJournalEntry(updatedOlder);
    expect(
      (await reloaded.getJournalEntries())
          .firstWhere((entry) => entry.id == 'entry-older')
          .notes,
      'Updated notes',
    );

    await reloaded.deleteJournalEntry('entry-newer');
    expect(
      (await reloaded.getJournalEntries()).map((entry) => entry.id),
      isNot(contains('entry-newer')),
    );
  });

  test('clearAll removes stored user data', () async {
    final service = await _createService();
    await service.updateUserProgress('contracts-basics', 0.5);
    await service.markLessonCompleted('contracts-basics');
    await service.toggleBookmarkedClause('clause-1');
    await service.setChecklistState('work', ['1']);
    await service.addReflection('A note');

    await service.clearAll();

    expect(await service.getUserProgress(), isEmpty);
    expect(await service.getCompletedLessonIds(), isEmpty);
    expect(await service.getBookmarkedClauseIds(), isEmpty);
    expect(await service.getChecklistStates(), isEmpty);
    expect(await service.getJournalEntries(), isEmpty);
  });
}
