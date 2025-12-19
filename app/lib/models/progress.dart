import 'package:cloud_firestore/cloud_firestore.dart';

/// Progress model representing a user's progress through a course.
class Progress {
  final String courseId;
  final int currentModule;
  final List<int> completedModules;
  final Map<int, List<int>> moduleAnswers;
  final bool examStarted;
  final bool examCompleted;
  final double? examScore;
  final List<int> examAnswers;
  final DateTime startedAt;
  final DateTime lastAccessedAt;
  final DateTime? completedAt;

  const Progress({
    required this.courseId,
    this.currentModule = 0,
    this.completedModules = const [],
    this.moduleAnswers = const {},
    this.examStarted = false,
    this.examCompleted = false,
    this.examScore,
    this.examAnswers = const [],
    required this.startedAt,
    required this.lastAccessedAt,
    this.completedAt,
  });

  /// Creates a Progress from a Firestore document.
  factory Progress.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;

    // Parse module answers from Firestore map
    final rawAnswers = data['moduleAnswers'] as Map<String, dynamic>? ?? {};
    final moduleAnswers = rawAnswers.map(
      (key, value) => MapEntry(
        int.parse(key),
        (value as List<dynamic>).cast<int>(),
      ),
    );

    return Progress(
      courseId: doc.id,
      currentModule: data['currentModule'] as int? ?? 0,
      completedModules:
          (data['completedModules'] as List<dynamic>?)?.cast<int>() ?? [],
      moduleAnswers: moduleAnswers,
      examStarted: data['examStarted'] as bool? ?? false,
      examCompleted: data['examCompleted'] as bool? ?? false,
      examScore: (data['examScore'] as num?)?.toDouble(),
      examAnswers:
          (data['examAnswers'] as List<dynamic>?)?.cast<int>() ?? [],
      startedAt: data['startedAt'] != null
          ? (data['startedAt'] as Timestamp).toDate()
          : DateTime.now(),
      lastAccessedAt: data['lastAccessedAt'] != null
          ? (data['lastAccessedAt'] as Timestamp).toDate()
          : DateTime.now(),
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// Converts this Progress to a Firestore document map.
  Map<String, dynamic> toFirestore() {
    return {
      'currentModule': currentModule,
      'completedModules': completedModules,
      'moduleAnswers': moduleAnswers.map(
        (key, value) => MapEntry(key.toString(), value),
      ),
      'examStarted': examStarted,
      'examCompleted': examCompleted,
      'examScore': examScore,
      'examAnswers': examAnswers,
      'startedAt': Timestamp.fromDate(startedAt),
      'lastAccessedAt': Timestamp.fromDate(lastAccessedAt),
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }

  /// Creates a new Progress for starting a course.
  factory Progress.start(String courseId) {
    final now = DateTime.now();
    return Progress(
      courseId: courseId,
      startedAt: now,
      lastAccessedAt: now,
    );
  }

  /// Creates a copy with optional field updates.
  Progress copyWith({
    int? currentModule,
    List<int>? completedModules,
    Map<int, List<int>>? moduleAnswers,
    bool? examStarted,
    bool? examCompleted,
    double? examScore,
    List<int>? examAnswers,
    DateTime? completedAt,
  }) {
    return Progress(
      courseId: courseId,
      currentModule: currentModule ?? this.currentModule,
      completedModules: completedModules ?? this.completedModules,
      moduleAnswers: moduleAnswers ?? this.moduleAnswers,
      examStarted: examStarted ?? this.examStarted,
      examCompleted: examCompleted ?? this.examCompleted,
      examScore: examScore ?? this.examScore,
      examAnswers: examAnswers ?? this.examAnswers,
      startedAt: startedAt,
      lastAccessedAt: DateTime.now(),
      completedAt: completedAt ?? this.completedAt,
    );
  }

  /// Returns true if the course is completed.
  bool get isCompleted => completedAt != null;

  /// Returns true if a specific module is completed.
  bool isModuleCompleted(int moduleIndex) {
    return completedModules.contains(moduleIndex);
  }

  /// Returns the completion percentage (0.0 - 1.0).
  double completionPercentage(int totalModules) {
    if (totalModules == 0) return 0.0;
    return completedModules.length / totalModules;
  }
}
