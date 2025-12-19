import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/course_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/course_content_parser.dart';
import '../../widgets/questionnaire_widget.dart';

/// Provider for parsed exam content.
final parsedExamProvider =
    FutureProvider.family<ExamContent?, String>((ref, contentPath) async {
  final content = await ref.watch(courseContentProvider(contentPath).future);
  return CourseContentParser.parseExam(content);
});

/// Screen for taking the final exam.
class CourseExamScreen extends ConsumerStatefulWidget {
  final String courseId;

  const CourseExamScreen({
    super.key,
    required this.courseId,
  });

  @override
  ConsumerState<CourseExamScreen> createState() => _CourseExamScreenState();
}

class _CourseExamScreenState extends ConsumerState<CourseExamScreen> {
  bool _examSubmitted = false;
  QuestionnaireResult? _result;

  void _handleSubmit(QuestionnaireResult result) {
    setState(() {
      _examSubmitted = true;
      _result = result;
    });

    // Save exam result to Firestore
    final user = ref.read(currentUserProvider);
    if (user != null) {
      ref.read(courseServiceProvider).completeExam(
            courseId: widget.courseId,
            userId: user.uid,
            score: result.correctAnswers,
            totalQuestions: result.totalQuestions,
          );
    }

    // Show result dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(result.allCorrect ? 'Congratulations!' : 'Exam Complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              result.allCorrect ? Icons.emoji_events : Icons.assignment_turned_in,
              size: 64,
              color: result.allCorrect ? Colors.amber : Colors.blue,
            ),
            const SizedBox(height: 16),
            Text(
              'Score: ${result.correctAnswers}/${result.totalQuestions}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '${(result.score * 100).round()}%',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: result.score >= 0.7 ? Colors.green : Colors.orange,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              result.allCorrect
                  ? 'Perfect score! You have mastered this course.'
                  : result.score >= 0.7
                      ? 'Good job! You passed the exam.'
                      : 'Consider reviewing the modules and trying again.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/course/${widget.courseId}');
            },
            child: const Text('Back to Course'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseAsync = ref.watch(courseProvider(widget.courseId));

    return courseAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Final Exam')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Failed to load: $error')),
      ),
      data: (course) {
        if (course == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Not Found')),
            body: const Center(child: Text('Course not found')),
          );
        }

        final examAsync = ref.watch(parsedExamProvider(course.contentPath));

        return examAsync.when(
          loading: () => Scaffold(
            appBar: AppBar(title: const Text('Final Exam')),
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(child: Text('Failed to load exam: $error')),
          ),
          data: (exam) {
            if (exam == null || exam.questions.isEmpty) {
              return Scaffold(
                appBar: AppBar(title: const Text('Final Exam')),
                body: const Center(child: Text('No exam available for this course')),
              );
            }

            return Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => context.go('/course/${widget.courseId}'),
                ),
                title: Text('Final Exam: ${course.title}'),
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Answer all ${exam.questions.length} questions and submit to complete the exam.',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (!_examSubmitted)
                      QuestionnaireWidget(
                        questions: exam.questions
                            .map((q) => Question(
                                  text: q.question,
                                  options: q.options,
                                  correctIndex: q.correctIndex,
                                ))
                            .toList(),
                        title: 'Final Exam',
                        submitButtonText: 'Submit Exam',
                        onSubmit: _handleSubmit,
                      )
                    else
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                size: 64,
                                color: Colors.green,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Exam Submitted',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Score: ${_result?.correctAnswers}/${_result?.totalQuestions}',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                    SizedBox(height: 100 + MediaQuery.of(context).padding.bottom),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
