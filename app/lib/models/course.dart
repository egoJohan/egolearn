import 'package:cloud_firestore/cloud_firestore.dart';

/// Course status enum representing the lifecycle of a course.
enum CourseStatus {
  generating,
  validating,
  ready,
  failed,
  deleted;

  static CourseStatus fromString(String value) {
    return CourseStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => CourseStatus.failed,
    );
  }
}

/// Course model representing a learning course in Firestore.
class Course {
  final String id;
  final String creatorId;
  final String title;
  final String topic;
  final int level;
  final int moduleDurationMinutes;
  final String contentPath;
  final String? backgroundImage;
  final bool isPublic;
  final CourseStatus status;
  final int totalModules;
  final int examQuestionCount;
  final double? averageRating;
  final int reviewCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Course({
    required this.id,
    required this.creatorId,
    required this.title,
    required this.topic,
    required this.level,
    required this.moduleDurationMinutes,
    required this.contentPath,
    this.backgroundImage,
    this.isPublic = false,
    required this.status,
    required this.totalModules,
    required this.examQuestionCount,
    this.averageRating,
    this.reviewCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a Course from a Firestore document.
  factory Course.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Course(
      id: doc.id,
      creatorId: data['creatorId'] as String,
      title: data['title'] as String,
      topic: data['topic'] as String,
      level: (data['level'] as int?) ?? 1,
      moduleDurationMinutes: (data['moduleDurationMinutes'] ?? data['sessionDurationMinutes'] ?? 15) as int,
      contentPath: data['contentPath'] as String,
      backgroundImage: data['backgroundImage'] as String?,
      isPublic: data['isPublic'] as bool? ?? false,
      status: CourseStatus.fromString(data['status'] as String),
      totalModules: (data['totalModules'] ?? data['totalSessions'] ?? 0) as int,
      examQuestionCount: data['examQuestionCount'] as int? ?? 0,
      averageRating: (data['averageRating'] as num?)?.toDouble(),
      reviewCount: data['reviewCount'] as int? ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  /// Converts this Course to a Firestore document map.
  Map<String, dynamic> toFirestore() {
    return {
      'creatorId': creatorId,
      'title': title,
      'topic': topic,
      'level': level,
      'moduleDurationMinutes': moduleDurationMinutes,
      'contentPath': contentPath,
      'backgroundImage': backgroundImage,
      'isPublic': isPublic,
      'status': status.name,
      'totalModules': totalModules,
      'examQuestionCount': examQuestionCount,
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Creates a copy with optional field updates.
  Course copyWith({
    String? title,
    String? backgroundImage,
    bool? isPublic,
    CourseStatus? status,
    double? averageRating,
    int? reviewCount,
  }) {
    return Course(
      id: id,
      creatorId: creatorId,
      title: title ?? this.title,
      topic: topic,
      level: level,
      moduleDurationMinutes: moduleDurationMinutes,
      contentPath: contentPath,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      isPublic: isPublic ?? this.isPublic,
      status: status ?? this.status,
      totalModules: totalModules,
      examQuestionCount: examQuestionCount,
      averageRating: averageRating ?? this.averageRating,
      reviewCount: reviewCount ?? this.reviewCount,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  /// Returns true if the course is ready to be viewed.
  bool get isReady => status == CourseStatus.ready;

  /// Returns true if the course is being generated.
  bool get isGenerating =>
      status == CourseStatus.generating || status == CourseStatus.validating;

  /// Returns the level as a human-readable string.
  String get levelLabel {
    switch (level) {
      case 1:
        return 'Beginner';
      case 2:
        return 'Elementary';
      case 3:
        return 'Intermediate';
      case 4:
        return 'Advanced';
      default:
        return 'Unknown';
    }
  }
}
