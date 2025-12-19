import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/course.dart';
import '../models/progress.dart' show Progress;

/// Service for course-related Firestore and Cloud Function operations.
class CourseService {
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;
  final FirebaseStorage _storage;

  CourseService({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ?? FirebaseFunctions.instanceFor(region: 'europe-west1'),
        _storage = storage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _coursesCollection =>
      _firestore.collection('courses');

  /// Creates a new course by calling the generateCourse Cloud Function.
  /// Returns the course ID.
  Future<String> createCourse({
    required String topic,
    required int level,
    required int sessionDurationMinutes,
    required int numberOfModules,
  }) async {
    final callable = _functions.httpsCallable(
      'generateCourse',
      options: HttpsCallableOptions(timeout: const Duration(minutes: 10)),
    );
    final result = await callable.call<Map<String, dynamic>>({
      'topic': topic,
      'level': level,
      'sessionDurationMinutes': sessionDurationMinutes,
      'numberOfModules': numberOfModules,
    });
    return result.data['courseId'] as String;
  }

  /// Gets a stream of a single course by ID.
  Stream<Course?> watchCourse(String courseId) {
    return _coursesCollection.doc(courseId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Course.fromFirestore(doc);
    });
  }

  /// Gets a course by ID (one-time fetch).
  Future<Course?> getCourse(String courseId) async {
    final doc = await _coursesCollection.doc(courseId).get();
    if (!doc.exists) return null;
    return Course.fromFirestore(doc);
  }

  /// Gets all courses created by a user.
  Stream<List<Course>> watchUserCourses(String userId) {
    return _coursesCollection
        .where('creatorId', isEqualTo: userId)
        .where('status', isNotEqualTo: 'deleted')
        .orderBy('status')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList());
  }

  /// Gets public courses for discovery.
  Stream<List<Course>> watchPublicCourses({int limit = 20}) {
    return _coursesCollection
        .where('isPublic', isEqualTo: true)
        .where('status', isEqualTo: 'ready')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList());
  }

  /// Gets top-rated public courses.
  Stream<List<Course>> watchTopRatedCourses({int limit = 10}) {
    return _coursesCollection
        .where('isPublic', isEqualTo: true)
        .where('status', isEqualTo: 'ready')
        .orderBy('averageRating', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList());
  }

  /// Updates course visibility (public/private).
  Future<void> updateVisibility(String courseId, bool isPublic) async {
    await _coursesCollection.doc(courseId).update({
      'isPublic': isPublic,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Soft-deletes a course by setting status to 'deleted'.
  Future<void> deleteCourse(String courseId) async {
    await _coursesCollection.doc(courseId).update({
      'status': 'deleted',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Fetches course content from Firebase Storage.
  Future<String> getCourseContent(String contentPath) async {
    final ref = _storage.ref(contentPath);
    final data = await ref.getData(10 * 1024 * 1024);
    if (data == null) throw Exception('Course content not found');
    return String.fromCharCodes(data);
  }

  /// Gets user progress for a course.
  Stream<Progress?> watchProgress(String courseId, String userId) {
    return _coursesCollection
        .doc(courseId)
        .collection('progress')
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return Progress.fromFirestore(doc);
    });
  }

  /// Updates user progress for a course.
  Future<void> updateProgress({
    required String courseId,
    required String userId,
    required int currentSession,
    required int totalSessions,
    List<int>? completedSessions,
    Map<int, bool>? validationAnswers,
    bool? examCompleted,
    int? examScore,
  }) async {
    final progressRef =
        _coursesCollection.doc(courseId).collection('progress').doc(userId);

    final data = <String, dynamic>{
      'currentSession': currentSession,
      'totalSessions': totalSessions,
      'lastAccessedAt': FieldValue.serverTimestamp(),
    };

    if (completedSessions != null) {
      data['completedSessions'] = completedSessions;
    }
    if (validationAnswers != null) {
      data['validationAnswers'] = validationAnswers;
    }
    if (examCompleted != null) {
      data['examCompleted'] = examCompleted;
    }
    if (examScore != null) {
      data['examScore'] = examScore;
    }

    await progressRef.set(data, SetOptions(merge: true));
  }

  /// Marks a module as completed.
  Future<void> completeModule({
    required String courseId,
    required String userId,
    required int moduleIndex,
    required int totalModules,
  }) async {
    final progressRef =
        _coursesCollection.doc(courseId).collection('progress').doc(userId);

    final nextModule = moduleIndex + 1 < totalModules
        ? moduleIndex + 1
        : moduleIndex;

    // Check if progress exists to set startedAt only on first access
    final doc = await progressRef.get();
    final data = <String, dynamic>{
      'completedModules': FieldValue.arrayUnion([moduleIndex]),
      'currentModule': nextModule,
      'totalModules': totalModules,
      'lastAccessedAt': FieldValue.serverTimestamp(),
    };
    if (!doc.exists) {
      data['startedAt'] = FieldValue.serverTimestamp();
    }
    await progressRef.set(data, SetOptions(merge: true));
  }

  /// Records exam completion.
  Future<void> completeExam({
    required String courseId,
    required String userId,
    required int score,
    required int totalQuestions,
  }) async {
    final progressRef =
        _coursesCollection.doc(courseId).collection('progress').doc(userId);

    await progressRef.set({
      'examCompleted': true,
      'examScore': score,
      'examTotalQuestions': totalQuestions,
      'examCompletedAt': FieldValue.serverTimestamp(),
      'lastAccessedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
