import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/course_provider.dart';
import '../../services/course_service.dart';

/// Screen for creating a new course.
class CreateCourseScreen extends ConsumerStatefulWidget {
  const CreateCourseScreen({super.key});

  @override
  ConsumerState<CreateCourseScreen> createState() => _CreateCourseScreenState();
}

class _CreateCourseScreenState extends ConsumerState<CreateCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController();
  int _selectedLevel = 1;
  int _numberOfModules = 5;
  int _moduleDuration = 30;
  bool _isLoading = false;
  String? _currentCourseId;
  StreamSubscription? _courseSubscription;

  static const _levelLabels = ['Beginner', 'Elementary', 'Intermediate', 'Advanced'];

  String get _levelLabel => _levelLabels[_selectedLevel - 1];

  @override
  void dispose() {
    _topicController.dispose();
    _courseSubscription?.cancel();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Show progress dialog
    if (mounted) {
      _showProgressDialog();
    }

    try {
      final courseId = await ref.read(courseCreationProvider.notifier).createCourse(
        topic: _topicController.text.trim(),
        level: _selectedLevel,
        sessionDurationMinutes: _moduleDuration,
        numberOfModules: _numberOfModules,
      );

      if (courseId != null && mounted) {
        Navigator.of(context).pop(); // Close dialog
        context.go('/course/$courseId');
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create course: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showProgressDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _CourseCreationProgressDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Course'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: 24 + MediaQuery.of(context).padding.bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'What do you want to learn?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _topicController,
                decoration: const InputDecoration(
                  labelText: 'Topic',
                  hintText: 'e.g., Introduction to Python programming',
                  helperText: 'Describe what you want to learn',
                ),
                maxLines: 3,
                textInputAction: TextInputAction.done,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a topic';
                  }
                  if (value.length < 10) {
                    return 'Please provide more detail (at least 10 characters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Starting level',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    _levelLabel,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _selectedLevel.toDouble(),
                min: 1,
                max: 4,
                divisions: 3,
                onChanged: (value) {
                  setState(() {
                    _selectedLevel = value.round();
                  });
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Number of modules',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '$_numberOfModules',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _numberOfModules.toDouble(),
                min: 3,
                max: 10,
                divisions: 7,
                onChanged: (value) {
                  setState(() {
                    _numberOfModules = value.round();
                  });
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Duration per module',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '$_moduleDuration min',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _moduleDuration.toDouble(),
                min: 10,
                max: 60,
                divisions: 10,
                onChanged: (value) {
                  setState(() {
                    _moduleDuration = value.round();
                  });
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Total course time: ${_numberOfModules * _moduleDuration} min '
                        '(~${((_numberOfModules * _moduleDuration) / 60).toStringAsFixed(1)} hours)',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _isLoading ? null : _handleCreate,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate Course'),
              ),
              const SizedBox(height: 16),
              Text(
                'The AI will create a personalized course based on your topic, '
                'level, and time preferences. This may take up to a minute.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog showing course creation progress.
class _CourseCreationProgressDialog extends StatefulWidget {
  const _CourseCreationProgressDialog();

  @override
  State<_CourseCreationProgressDialog> createState() => _CourseCreationProgressDialogState();
}

class _CourseCreationProgressDialogState extends State<_CourseCreationProgressDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _currentStep = 0;
  String _statusText = 'Starting...';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _simulateProgress();
  }

  void _simulateProgress() async {
    // Step through progress stages with timing
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() { _currentStep = 1; _statusText = 'Creating outline...'; });

    await Future.delayed(const Duration(seconds: 8));
    if (mounted) setState(() { _currentStep = 2; _statusText = 'Writing module 1...'; });

    await Future.delayed(const Duration(seconds: 12));
    if (mounted) setState(() { _statusText = 'Writing module 2...'; });

    await Future.delayed(const Duration(seconds: 12));
    if (mounted) setState(() { _statusText = 'Writing module 3...'; });

    await Future.delayed(const Duration(seconds: 12));
    if (mounted) setState(() { _currentStep = 3; _statusText = 'Creating exam...'; });

    await Future.delayed(const Duration(seconds: 8));
    if (mounted) setState(() { _currentStep = 4; _statusText = 'Saving course...'; });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RotationTransition(
              turns: _controller,
              child: Icon(
                Icons.auto_awesome,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Creating Your Course',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _statusText,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _currentStep / 5,
                minHeight: 8,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'This may take 1-2 minutes depending on\nthe number of modules.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
