import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/course_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/questionnaire_widget.dart';
import 'course_module_screen.dart';

/// Screen for module validation questions.
class ModuleQuestionsScreen extends ConsumerStatefulWidget {
  final String courseId;
  final int moduleIndex;

  const ModuleQuestionsScreen({
    super.key,
    required this.courseId,
    required this.moduleIndex,
  });

  @override
  ConsumerState<ModuleQuestionsScreen> createState() =>
      _ModuleQuestionsScreenState();
}

class _ModuleQuestionsScreenState extends ConsumerState<ModuleQuestionsScreen> {
  bool _questionsCompleted = false;
  QuestionnaireResult? _result;

  void _handleSubmit(QuestionnaireResult result) {
    setState(() {
      _questionsCompleted = true;
      _result = result;
    });
  }

  Future<void> _handleContinue(int totalModules) async {
    final user = ref.read(currentUserProvider);
    final isLastModule = widget.moduleIndex >= totalModules - 1;

    // Mark module as completed
    if (user != null) {
      await ref.read(courseServiceProvider).completeModule(
            courseId: widget.courseId,
            userId: user.uid,
            moduleIndex: widget.moduleIndex,
            totalModules: totalModules,
          );
      ref.invalidate(courseProgressProvider(widget.courseId));
    }

    if (!mounted) return;

    if (isLastModule) {
      // Go back to course detail
      context.go('/course/${widget.courseId}');
    } else {
      // Go to next module
      context.go('/course/${widget.courseId}/module/${widget.moduleIndex + 1}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final courseAsync = ref.watch(courseProvider(widget.courseId));

    return courseAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Questions')),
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

        final modulesAsync =
            ref.watch(parsedModulesProvider(course.contentPath));

        return modulesAsync.when(
          loading: () => Scaffold(
            appBar: AppBar(title: const Text('Questions')),
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(child: Text('Failed to load: $error')),
          ),
          data: (modules) {
            if (widget.moduleIndex >= modules.length) {
              return Scaffold(
                appBar: AppBar(title: const Text('Not Found')),
                body: const Center(child: Text('Module not found')),
              );
            }

            final module = modules[widget.moduleIndex];
            final totalModules = modules.length;
            final isLastModule = widget.moduleIndex >= totalModules - 1;

            if (module.questions.isEmpty) {
              // No questions - auto continue
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _handleContinue(totalModules);
              });
              return Scaffold(
                appBar: AppBar(title: const Text('Questions')),
                body: const Center(child: CircularProgressIndicator()),
              );
            }

            return Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.go(
                    '/course/${widget.courseId}/module/${widget.moduleIndex}',
                  ),
                ),
                title: Text('Module ${widget.moduleIndex + 1} Questions'),
              ),
              body: Column(
                children: [
                  // Progress indicator
                  LinearProgressIndicator(
                    value: (widget.moduleIndex + 1) / totalModules,
                    minHeight: 4,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Card(
                            color:
                                Theme.of(context).colorScheme.primaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.quiz,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Check your understanding of "${module.title}"',
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (!_questionsCompleted)
                            QuestionnaireWidget(
                              questions: module.questions
                                  .map((q) => Question(
                                        text: q.question,
                                        options: q.options,
                                        correctIndex: q.correctIndex,
                                      ))
                                  .toList(),
                              title: 'Module Questions',
                              submitButtonText: 'Submit Answers',
                              onSubmit: _handleSubmit,
                            )
                          else
                            _buildResultCard(context),
                          SizedBox(
                            height:
                                100 + MediaQuery.of(context).padding.bottom,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: _questionsCompleted
                  ? SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: FilledButton.icon(
                          onPressed: () => _handleContinue(totalModules),
                          icon: Icon(
                              isLastModule ? Icons.check : Icons.arrow_forward),
                          label: Text(isLastModule
                              ? 'Complete Module'
                              : 'Next Module'),
                        ),
                      ),
                    )
                  : null,
            );
          },
        );
      },
    );
  }

  Widget _buildResultCard(BuildContext context) {
    final result = _result!;
    final passed = result.score >= 0.7;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              passed ? Icons.check_circle : Icons.info_outline,
              size: 64,
              color: passed ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 16),
            Text(
              passed ? 'Great job!' : 'Keep learning!',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Score: ${result.correctAnswers}/${result.totalQuestions}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '${(result.score * 100).round()}%',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: passed ? Colors.green : Colors.orange,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              passed
                  ? 'You have a good understanding of this module.'
                  : 'Consider reviewing the material again.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
