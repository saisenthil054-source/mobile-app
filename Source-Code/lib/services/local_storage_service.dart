import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/learning_log_entry.dart';
import '../models/model_enums.dart';

class LocalStorageService {
  LocalStorageService(this._preferences);

  static const progressKey = 'clausewise.progress.v1';
  static const completedLessonsKey = 'clausewise.completed_lessons.v1';
  static const bookmarkedClausesKey = 'clausewise.bookmarked_clauses.v1';
  static const checklistStatesKey = 'clausewise.checklist_states.v1';
  static const journalEntriesKey = 'clausewise.journal_entries.v1';

  static LocalStorageService? _instance;

  final SharedPreferences _preferences;

  static Future<LocalStorageService> getInstance() async {
    final existing = _instance;
    if (existing != null) return existing;
    final preferences = await SharedPreferences.getInstance();
    final service = LocalStorageService(preferences);
    _instance = service;
    return service;
  }

  static void resetInstanceForTesting() {
    _instance = null;
  }

  Future<void> clearAll() async {
    await Future.wait([
      _preferences.remove(progressKey),
      _preferences.remove(completedLessonsKey),
      _preferences.remove(bookmarkedClausesKey),
      _preferences.remove(checklistStatesKey),
      _preferences.remove(journalEntriesKey),
    ]);
  }

  Future<Map<String, double>> getUserProgress() async {
    final decoded = _decodeMap(_preferences.getString(progressKey));
    return {
      for (final entry in decoded.entries)
        entry.key: _clampProgress(entry.value),
    };
  }

  Future<void> saveUserProgress(Map<String, double> progress) async {
    final sanitized = {
      for (final entry in progress.entries)
        entry.key: _clampProgress(entry.value),
    };
    await _preferences.setString(progressKey, jsonEncode(sanitized));
  }

  Future<void> updateUserProgress(String itemId, double progress) async {
    final current = await getUserProgress();
    current[itemId] = _clampProgress(progress);
    await saveUserProgress(current);
  }

  Future<double> getUserProgressFor(String itemId) async {
    final progress = await getUserProgress();
    return progress[itemId] ?? 0;
  }

  Future<void> removeUserProgress(String itemId) async {
    final current = await getUserProgress();
    if (current.remove(itemId) != null) {
      await saveUserProgress(current);
    }
  }

  Future<Set<String>> getCompletedLessonIds() =>
      _readStringSet(completedLessonsKey);

  Future<bool> isLessonCompleted(String lessonId) async {
    final completed = await getCompletedLessonIds();
    return completed.contains(lessonId);
  }

  Future<void> setCompletedLessonIds(Iterable<String> lessonIds) async {
    await _writeStringSet(completedLessonsKey, lessonIds.toSet());
  }

  Future<void> markLessonCompleted(
    String lessonId, {
    bool completed = true,
  }) async {
    final ids = await getCompletedLessonIds();
    if (completed) {
      ids.add(lessonId);
    } else {
      ids.remove(lessonId);
    }
    await _writeStringSet(completedLessonsKey, ids);
  }

  Future<Set<String>> getBookmarkedClauseIds() =>
      _readStringSet(bookmarkedClausesKey);

  Future<bool> isClauseBookmarked(String clauseId) async {
    final bookmarks = await getBookmarkedClauseIds();
    return bookmarks.contains(clauseId);
  }

  Future<void> setBookmarkedClauseIds(Iterable<String> clauseIds) async {
    await _writeStringSet(bookmarkedClausesKey, clauseIds.toSet());
  }

  Future<void> setClauseBookmarked(
    String clauseId, {
    required bool bookmarked,
  }) async {
    final bookmarks = await getBookmarkedClauseIds();
    if (bookmarked) {
      bookmarks.add(clauseId);
    } else {
      bookmarks.remove(clauseId);
    }
    await _writeStringSet(bookmarkedClausesKey, bookmarks);
  }

  Future<bool> toggleBookmarkedClause(String clauseId) async {
    final bookmarks = await getBookmarkedClauseIds();
    final isNowBookmarked = bookmarks.add(clauseId);
    if (!isNowBookmarked) {
      bookmarks.remove(clauseId);
    }
    await _writeStringSet(bookmarkedClausesKey, bookmarks);
    return isNowBookmarked;
  }

  Future<Map<String, Set<String>>> getChecklistStates() async {
    final decoded = _decodeMap(_preferences.getString(checklistStatesKey));
    return {
      for (final entry in decoded.entries)
        entry.key: _decodeStringIterable(entry.value),
    };
  }

  Future<Set<String>> getChecklistState(String checklistId) async {
    final states = await getChecklistStates();
    return states[checklistId] ?? <String>{};
  }

  Future<void> setChecklistState(
    String checklistId,
    Iterable<String> checkedItemIds,
  ) async {
    final states = await getChecklistStates();
    states[checklistId] = checkedItemIds.toSet();
    final encoded = {
      for (final entry in states.entries)
        entry.key: entry.value.toList()..sort(),
    };
    await _preferences.setString(checklistStatesKey, jsonEncode(encoded));
  }

  Future<bool> toggleChecklistItem(String checklistId, String itemId) async {
    final states = await getChecklistStates();
    final checkedItems = states.putIfAbsent(checklistId, () => <String>{});
    final isNowChecked = checkedItems.add(itemId);
    if (!isNowChecked) {
      checkedItems.remove(itemId);
    }
    await setChecklistState(checklistId, checkedItems);
    return isNowChecked;
  }

  Future<void> clearChecklistState(String checklistId) async {
    final states = await getChecklistStates();
    states.remove(checklistId);
    final encoded = {
      for (final entry in states.entries)
        entry.key: entry.value.toList()..sort(),
    };
    await _preferences.setString(checklistStatesKey, jsonEncode(encoded));
  }

  Future<List<LearningLogEntry>> getJournalEntries() async {
    final raw = _preferences.getString(journalEntriesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final entries = decoded
          .whereType<Map>()
          .map(
            (entry) =>
                LearningLogEntry.fromJson(Map<String, dynamic>.from(entry)),
          )
          .toList();
      entries.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
      return entries;
    } on FormatException {
      return [];
    }
  }

  Future<void> saveJournalEntries(Iterable<LearningLogEntry> entries) async {
    final sorted = entries.toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    await _preferences.setString(
      journalEntriesKey,
      jsonEncode(sorted.map((entry) => entry.toJson()).toList()),
    );
  }

  Future<void> upsertJournalEntry(LearningLogEntry entry) async {
    final entries = await getJournalEntries();
    final index = entries.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      entries.add(entry);
    } else {
      entries[index] = entry;
    }
    await saveJournalEntries(entries);
  }

  Future<void> addJournalEntry(LearningLogEntry entry) =>
      upsertJournalEntry(entry);

  Future<void> deleteJournalEntry(String entryId) async {
    final entries = await getJournalEntries();
    entries.removeWhere((entry) => entry.id == entryId);
    await saveJournalEntries(entries);
  }

  Future<LearningLogEntry> addReflection(
    String text, {
    String title = 'Personal reflection',
    String? lessonId,
    DateTime? occurredAt,
  }) async {
    final timestamp = occurredAt ?? DateTime.now();
    final entry = LearningLogEntry(
      id: 'reflection-${timestamp.microsecondsSinceEpoch}',
      entryType: LearningLogEntryType.reflection,
      title: title,
      occurredAt: timestamp,
      lessonId: lessonId,
      notes: text.trim(),
    );
    await upsertJournalEntry(entry);
    return entry;
  }

  double _clampProgress(Object? value) {
    final number = value is num
        ? value.toDouble()
        : double.tryParse(value?.toString() ?? '') ?? 0;
    return number.clamp(0.0, 1.0).toDouble();
  }

  Map<String, dynamic> _decodeMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } on FormatException {
      return {};
    }
    return {};
  }

  Set<String> _decodeStringIterable(Object? raw) {
    if (raw is List) {
      return raw.map((item) => item.toString()).toSet();
    }
    return <String>{};
  }

  Future<Set<String>> _readStringSet(String key) async {
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((item) => item.toString()).toSet();
      }
    } on FormatException {
      return <String>{};
    }
    return <String>{};
  }

  Future<void> _writeStringSet(String key, Set<String> values) async {
    final list = values.toList()..sort();
    await _preferences.setString(key, jsonEncode(list));
  }
}
