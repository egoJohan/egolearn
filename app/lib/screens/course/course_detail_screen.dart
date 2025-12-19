import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/course.dart';
import '../../providers/course_provider.dart';
import '../../providers/auth_provider.dart';
import 'course_module_screen.dart';

/// Screen showing course details and module list.
class CourseDetailScreen extends ConsumerWidget {
  final String courseId;

  const CourseDetailScreen({
    super.key,
    required this.courseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courseAsync = ref.watch(courseProvider(courseId));
    final progressAsync = ref.watch(courseProgressProvider(courseId));
    final user = ref.watch(currentUserProvider);

    return courseAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/'),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Failed to load course: $error',
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Go Home'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: () => ref.invalidate(courseProvider(courseId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      data: (course) {
        if (course == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Not Found')),
            body: const Center(child: Text('Course not found')),
          );
        }

        final isOwner = user?.uid == course.creatorId;
        final progress = progressAsync.valueOrNull;
        final completedModules = progress?.completedModules ?? [];
        final modulesAsync = ref.watch(parsedModulesProvider(course.contentPath));
        final modules = modulesAsync.valueOrNull ?? [];

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildAppBar(context, course, isOwner, ref),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCourseInfo(context, course),
                      const SizedBox(height: 24),
                      if (course.isGenerating) ...[
                        _buildGeneratingState(context, course),
                      ] else if (course.status == CourseStatus.failed) ...[
                        _buildFailedState(context),
                      ] else ...[
                        if (progress != null) ...[
                          _buildProgressSection(context, course, progress),
                          const SizedBox(height: 24),
                        ],
                        Text(
                          'Modules',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ),
              if (course.isReady)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final isCompleted = completedModules.contains(index);
                      final isCurrent = index == (progress?.currentModule ?? 0);
                      final module = index < modules.length ? modules[index] : null;

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: InkWell(
                          onTap: () => context.push('/course/$courseId/module/$index'),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  backgroundColor: isCompleted
                                      ? Colors.green
                                      : isCurrent
                                          ? Theme.of(context).colorScheme.primary
                                          : Theme.of(context)
                                              .colorScheme
                                              .surfaceContainerHighest,
                                  child: isCompleted
                                      ? const Icon(Icons.check, color: Colors.white)
                                      : Text(
                                          '${index + 1}',
                                          style: TextStyle(
                                            color: isCurrent
                                                ? Theme.of(context).colorScheme.onPrimary
                                                : Theme.of(context)
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        module?.title ?? 'Module ${index + 1}',
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      if (module?.hasOverview == true) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          module!.overview,
                                          style: Theme.of(context).textTheme.bodySmall,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                      const SizedBox(height: 4),
                                      Text(
                                        '${course.moduleDurationMinutes} min',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Theme.of(context).colorScheme.outline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isCurrent)
                                  const Icon(Icons.play_arrow)
                                else if (isCompleted)
                                  const Icon(Icons.check_circle, color: Colors.green),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: course.totalModules,
                  ),
                ),
              if (course.isReady && course.examQuestionCount > 0)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(),
                        const SizedBox(height: 16),
                        Text(
                          'Final Exam',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: progress?.examCompleted == true
                                  ? Colors.green
                                  : Theme.of(context).colorScheme.secondary,
                              child: Icon(
                                progress?.examCompleted == true
                                    ? Icons.emoji_events
                                    : Icons.quiz,
                                color: Colors.white,
                              ),
                            ),
                            title: const Text('Final Exam'),
                            subtitle: progress?.examCompleted == true
                                ? Text(
                                    'Score: ${progress!.examScore}/${course.examQuestionCount}')
                                : Text(
                                    '${course.examQuestionCount} questions'),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: () => context.push(
                              '/course/$courseId/exam',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.only(
                  bottom: 100 + MediaQuery.of(context).padding.bottom,
                ),
              ),
            ],
          ),
          floatingActionButton: course.isReady
              ? FloatingActionButton.extended(
                  onPressed: () {
                    final moduleIndex = progress?.currentModule ?? 0;
                    context.push('/course/$courseId/module/$moduleIndex');
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: Text(
                    progress == null ? 'Start Learning' : 'Continue',
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _buildAppBar(
    BuildContext context,
    Course course,
    bool isOwner,
    WidgetRef ref,
  ) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.go('/'),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          course.title,
          style: const TextStyle(
            shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
          ),
        ),
        background: course.backgroundImage != null
            ? Image.network(
                course.backgroundImage!,
                fit: BoxFit.cover,
              )
            : Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
      ),
      actions: [
        if (isOwner)
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'delete') {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Course'),
                    content: const Text(
                      'Are you sure you want to delete this course? This action cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref
                      .read(courseActionsProvider.notifier)
                      .deleteCourse(courseId);
                  if (context.mounted) {
                    context.go('/');
                  }
                }
              } else if (value == 'visibility') {
                await ref
                    .read(courseActionsProvider.notifier)
                    .updateVisibility(courseId, !course.isPublic);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'visibility',
                child: ListTile(
                  leading: Icon(
                    course.isPublic ? Icons.lock : Icons.public,
                  ),
                  title: Text(
                    course.isPublic ? 'Make Private' : 'Make Public',
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text('Delete', style: TextStyle(color: Colors.red)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildCourseInfo(BuildContext context, Course course) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          course.topic,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              avatar: const Icon(Icons.signal_cellular_alt, size: 18),
              label: Text(course.levelLabel),
            ),
            Chip(
              avatar: const Icon(Icons.schedule, size: 18),
              label: Text('${course.moduleDurationMinutes} min/module'),
            ),
            Chip(
              avatar: const Icon(Icons.library_books, size: 18),
              label: Text('${course.totalModules} modules'),
            ),
            if (course.averageRating != null)
              Chip(
                avatar: const Icon(Icons.star, size: 18, color: Colors.amber),
                label: Text(
                  '${course.averageRating!.toStringAsFixed(1)} (${course.reviewCount})',
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildGeneratingState(BuildContext context, Course course) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              course.status == CourseStatus.generating
                  ? 'Generating your course...'
                  : 'Validating course content...',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'This may take up to a minute. You can close this screen and come back later.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFailedState(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Course generation failed',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Something went wrong while generating your course. Please try creating a new one.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection(
    BuildContext context,
    Course course,
    dynamic progress,
  ) {
    final completedCount = progress?.completedModules?.length ?? 0;
    final progressValue =
        course.totalModules > 0 ? completedCount / course.totalModules : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Progress',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '$completedCount/${course.totalModules} modules',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progressValue,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              '${(progressValue * 100).toInt()}% complete',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
