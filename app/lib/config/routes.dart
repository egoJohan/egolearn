import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../screens/home/home_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/create/create_course_screen.dart';
import '../screens/course/course_detail_screen.dart';
import '../screens/course/course_module_screen.dart';
import '../screens/course/module_questions_screen.dart';
import '../screens/course/course_exam_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../providers/auth_provider.dart';

/// Route path constants.
class Routes {
  Routes._();

  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String createCourse = '/create';
  static const String courseDetail = '/course/:id';
  static const String courseModule = '/course/:id/module/:moduleIndex';
  static const String moduleQuestions = '/course/:id/module/:moduleIndex/questions';
  static const String courseExam = '/course/:id/exam';
  static const String profile = '/profile';
}

/// Router provider using GoRouter.
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: Routes.home,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == Routes.login ||
          state.matchedLocation == Routes.register;

      // Redirect to login if not logged in and not on auth route
      if (!isLoggedIn && !isAuthRoute) {
        return Routes.login;
      }

      // Redirect to home if logged in and on auth route
      if (isLoggedIn && isAuthRoute) {
        return Routes.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: Routes.createCourse,
        builder: (context, state) => const CreateCourseScreen(),
      ),
      GoRoute(
        path: Routes.courseDetail,
        builder: (context, state) {
          final courseId = state.pathParameters['id']!;
          return CourseDetailScreen(courseId: courseId);
        },
      ),
      GoRoute(
        path: Routes.courseModule,
        builder: (context, state) {
          final courseId = state.pathParameters['id']!;
          final moduleIndex = int.parse(state.pathParameters['moduleIndex']!);
          return CourseModuleScreen(
            courseId: courseId,
            moduleIndex: moduleIndex,
          );
        },
      ),
      GoRoute(
        path: Routes.moduleQuestions,
        builder: (context, state) {
          final courseId = state.pathParameters['id']!;
          final moduleIndex = int.parse(state.pathParameters['moduleIndex']!);
          return ModuleQuestionsScreen(
            courseId: courseId,
            moduleIndex: moduleIndex,
          );
        },
      ),
      GoRoute(
        path: Routes.courseExam,
        builder: (context, state) {
          final courseId = state.pathParameters['id']!;
          return CourseExamScreen(courseId: courseId);
        },
      ),
      GoRoute(
        path: Routes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
});
