import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/course.dart';
import '../models/progress.dart' show Progress;
import '../services/course_service.dart';
import 'auth_provider.dart';

/// Provider for the CourseService instance.
final courseServiceProvider = Provider<CourseService>((ref) {
  return CourseService();
});

/// Provider for watching a single course by ID.
final courseProvider =
    StreamProvider.family<Course?, String>((ref, courseId) {
  final service = ref.watch(courseServiceProvider);
  return service.watchCourse(courseId);
});

/// Provider for watching all courses created by the current user.
final userCoursesProvider = StreamProvider<List<Course>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);

  final service = ref.watch(courseServiceProvider);
  return service.watchUserCourses(user.uid);
});

/// Provider for watching public courses for discovery.
final publicCoursesProvider = StreamProvider<List<Course>>((ref) {
  final service = ref.watch(courseServiceProvider);
  return service.watchPublicCourses();
});

/// Provider for watching top-rated courses.
final topRatedCoursesProvider = StreamProvider<List<Course>>((ref) {
  final service = ref.watch(courseServiceProvider);
  return service.watchTopRatedCourses();
});

/// Provider for user's ongoing courses (in progress).
final ongoingCoursesProvider = Provider<List<Course>>((ref) {
  final courses = ref.watch(userCoursesProvider).valueOrNull ?? [];
  return courses.where((c) => c.isReady).toList();
});

/// Provider for user's generating courses.
final generatingCoursesProvider = Provider<List<Course>>((ref) {
  final courses = ref.watch(userCoursesProvider).valueOrNull ?? [];
  return courses.where((c) => c.isGenerating).toList();
});

/// Provider for watching progress on a specific course.
final courseProgressProvider =
    StreamProvider.family<Progress?, String>((ref, courseId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);

  final service = ref.watch(courseServiceProvider);
  return service.watchProgress(courseId, user.uid);
});

/// Provider for course content (fetched from Storage).
final courseContentProvider =
    FutureProvider.family<String, String>((ref, contentPath) async {
  final service = ref.watch(courseServiceProvider);
  return service.getCourseContent(contentPath);
});

/// State notifier for course creation.
class CourseCreationNotifier extends StateNotifier<AsyncValue<String?>> {
  final CourseService _service;

  CourseCreationNotifier(this._service) : super(const AsyncValue.data(null));

  Future<String?> createCourse({
    required String topic,
    required int level,
    required int sessionDurationMinutes,
    required int numberOfModules,
  }) async {
    state = const AsyncValue.loading();
    try {
      print('DEBUG: CourseCreationNotifier calling service.createCourse...');
      final courseId = await _service.createCourse(
        topic: topic,
        level: level,
        sessionDurationMinutes: sessionDurationMinutes,
        numberOfModules: numberOfModules,
      );
      print('DEBUG: CourseCreationNotifier got courseId: $courseId');
      state = AsyncValue.data(courseId);
      return courseId;
    } catch (e, st) {
      print('DEBUG: CourseCreationNotifier error: $e');
      print('DEBUG: CourseCreationNotifier stack: $st');
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

/// Provider for course creation state.
final courseCreationProvider =
    StateNotifierProvider<CourseCreationNotifier, AsyncValue<String?>>((ref) {
  final service = ref.watch(courseServiceProvider);
  return CourseCreationNotifier(service);
});

/// State notifier for course actions (delete, update visibility).
class CourseActionsNotifier extends StateNotifier<AsyncValue<void>> {
  final CourseService _service;

  CourseActionsNotifier(this._service) : super(const AsyncValue.data(null));

  Future<void> deleteCourse(String courseId) async {
    state = const AsyncValue.loading();
    try {
      await _service.deleteCourse(courseId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateVisibility(String courseId, bool isPublic) async {
    state = const AsyncValue.loading();
    try {
      await _service.updateVisibility(courseId, isPublic);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

/// Provider for course actions.
final courseActionsProvider =
    StateNotifierProvider<CourseActionsNotifier, AsyncValue<void>>((ref) {
  final service = ref.watch(courseServiceProvider);
  return CourseActionsNotifier(service);
});
