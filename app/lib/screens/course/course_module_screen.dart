import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:markdown/markdown.dart' as md;

import '../../providers/course_provider.dart';
import '../../utils/code_syntax_highlighter.dart';
import '../../utils/course_content_parser.dart';

/// Provider for parsed course modules.
final parsedModulesProvider =
    FutureProvider.family<List<ModuleContent>, String>((ref, contentPath) async {
  final content = await ref.watch(courseContentProvider(contentPath).future);
  return CourseContentParser.parseModules(content);
});

/// Screen for viewing and completing a course module.
class CourseModuleScreen extends ConsumerStatefulWidget {
  final String courseId;
  final int moduleIndex;

  const CourseModuleScreen({
    super.key,
    required this.courseId,
    required this.moduleIndex,
  });

  @override
  ConsumerState<CourseModuleScreen> createState() => _CourseModuleScreenState();
}

class _CourseModuleScreenState extends ConsumerState<CourseModuleScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final courseAsync = ref.watch(courseProvider(widget.courseId));

    return courseAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text('Module ${widget.moduleIndex + 1}')),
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
            appBar: AppBar(title: Text('Module ${widget.moduleIndex + 1}')),
            body: const Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(child: Text('Failed to load content: $error')),
          ),
          data: (modules) {
            if (widget.moduleIndex >= modules.length) {
              return Scaffold(
                appBar: AppBar(title: const Text('Not Found')),
                body: const Center(child: Text('Module not found')),
              );
            }

            final module = modules[widget.moduleIndex];

            return Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => context.go('/course/${widget.courseId}'),
                ),
                title: Text(module.title),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.text_increase),
                    onPressed: () {
                      // TODO: Implement text size adjustment
                    },
                  ),
                ],
              ),
              body: Column(
                children: [
                  // Progress indicator
                  LinearProgressIndicator(
                    value: (widget.moduleIndex + 1) / modules.length,
                    minHeight: 4,
                  ),
                  Expanded(
                    child: Scrollbar(
                      controller: _scrollController,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (module.hasOverview) ...[
                              Text(
                                module.overview,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              const Divider(height: 32),
                            ],
                            MarkdownBody(
                              data: module.content,
                              selectable: true,
                              extensionSet: md.ExtensionSet.gitHubFlavored,
                              styleSheet: MarkdownStyleSheet(
                                h1: Theme.of(context).textTheme.headlineMedium,
                                h2: Theme.of(context).textTheme.headlineSmall,
                                h3: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                h3Padding: const EdgeInsets.only(top: 16, bottom: 4),
                                p: Theme.of(context).textTheme.bodyLarge,
                                code: TextStyle(
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                                  fontFamily: 'RobotoMono',
                                  fontSize: 12,
                                ),
                                codeblockPadding: const EdgeInsets.all(12),
                                codeblockDecoration: BoxDecoration(
                                  color: Theme.of(context).brightness == Brightness.dark
                                      ? const Color(0xFF282c34)
                                      : const Color(0xFFF6F8FA),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              syntaxHighlighter: CodeSyntaxHighlighter(
                                isDark: Theme.of(context).brightness == Brightness.dark,
                              ),
                              onTapLink: (text, href, title) {
                                _handleLinkTap(context, href);
                              },
                            ),
                            SizedBox(height: 100 + MediaQuery.of(context).padding.bottom),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: _buildBottomBar(context, modules.length),
            );
          },
        );
      },
    );
  }

  Widget _buildBottomBar(BuildContext context, int totalModules) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (widget.moduleIndex > 0)
              OutlinedButton.icon(
                onPressed: () {
                  context.go(
                    '/course/${widget.courseId}/module/${widget.moduleIndex - 1}',
                  );
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Previous'),
              ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () {
                // Navigate to questions page
                context.push(
                  '/course/${widget.courseId}/module/${widget.moduleIndex}/questions',
                );
              },
              icon: const Icon(Icons.quiz),
              label: const Text('Questions'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleLinkTap(BuildContext context, String? href) {
    if (href == null) return;

    // Handle cross-references to other courses
    if (href.startsWith('egopedia://course/')) {
      final courseId = href.replaceFirst('egopedia://course/', '');
      context.push('/course/$courseId');
    } else if (href.startsWith('http://') || href.startsWith('https://')) {
      // TODO: Open in external browser
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Opening: $href')),
      );
    }
  }
}

