enum DifficultyLevel {
  beginner,
  intermediate,
  advanced;

  String get label {
    switch (this) {
      case DifficultyLevel.beginner:
        return 'Beginner';
      case DifficultyLevel.intermediate:
        return 'Intermediate';
      case DifficultyLevel.advanced:
        return 'Advanced';
    }
  }
}

enum RedFlagSeverity {
  low,
  medium,
  high;

  String get label {
    switch (this) {
      case RedFlagSeverity.low:
        return 'Low';
      case RedFlagSeverity.medium:
        return 'Medium';
      case RedFlagSeverity.high:
        return 'High';
    }
  }
}

enum LearningLogEntryType {
  lessonCompleted,
  practiceCompleted,
  reflection,
  guidanceProgress;

  String get label {
    switch (this) {
      case LearningLogEntryType.lessonCompleted:
        return 'Lesson completed';
      case LearningLogEntryType.practiceCompleted:
        return 'Practice completed';
      case LearningLogEntryType.reflection:
        return 'Reflection';
      case LearningLogEntryType.guidanceProgress:
        return 'Guidance progress';
    }
  }
}
