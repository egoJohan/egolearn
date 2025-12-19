/// Parsed course content with title, overview, and modules.
class ParsedCourse {
  final String title;
  final String overview;
  final List<ModuleContent> modules;

  const ParsedCourse({
    required this.title,
    this.overview = '',
    required this.modules,
  });

  bool get hasOverview => overview.isNotEmpty;
}

/// Utility class for parsing course content markdown.
///
/// Content structure:
/// - # Course Title (level 1) - one per file
/// - Paragraph after # = course overview
/// - ## Module Title (level 2) - module titles
/// - Paragraph after ## before first ### = module overview
/// - ### Section (level 3) - internal module headings
class CourseContentParser {
  /// Parses markdown content and extracts course info and modules.
  ///
  /// Heading hierarchy:
  /// - # = Course title (one per file)
  /// - ## = Module titles
  /// - ### = Internal module section headings
  static ParsedCourse parseCourse(String markdown) {
    final lines = markdown.split('\n');

    String courseTitle = '';
    final courseOverviewBuffer = StringBuffer();
    final modules = <ModuleContent>[];

    String? currentModuleTitle;
    final moduleOverviewBuffer = StringBuffer();
    final moduleContentBuffer = StringBuffer();
    final questions = <ValidationQuestion>[];
    bool foundFirstModuleSection = false;
    bool foundFirstModule = false;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];

      // # = Course title (level 1)
      if (line.startsWith('# ') && !line.startsWith('## ')) {
        courseTitle = line.substring(2).trim();
      }
      // ## = Module title or Exam (level 2)
      else if (line.startsWith('## ') && !line.startsWith('### ')) {
        // Save previous module if exists
        if (currentModuleTitle != null) {
          // Parse questions from content before saving
          final contentStr = moduleContentBuffer.toString();
          final parsedQuestions = _parseQuestionsFromContent(contentStr);
          final contentWithoutQuestions = _removeQuestionsSection(contentStr);

          modules.add(ModuleContent(
            title: currentModuleTitle,
            overview: moduleOverviewBuffer.toString().trim(),
            content: contentWithoutQuestions.trim(),
            questions: parsedQuestions,
          ));
          moduleOverviewBuffer.clear();
          moduleContentBuffer.clear();
          questions.clear();
        }

        // Check if this is the Exam section
        var title = line.substring(3).trim();
        if (title.toLowerCase() == 'exam' || title.toLowerCase() == 'final exam') {
          currentModuleTitle = null; // Stop processing modules
          continue;
        }

        // Extract module title, stripping "Module N:" prefix if present
        final prefixMatch = RegExp(r'^(Module|Session)\s+\d+:\s*').firstMatch(title);
        if (prefixMatch != null) {
          title = title.substring(prefixMatch.end);
        }
        currentModuleTitle = title;
        foundFirstModuleSection = false;
        foundFirstModule = true;
      }
      // ### = Internal section heading (level 3)
      else if (line.startsWith('### ')) {
        if (currentModuleTitle != null) {
          foundFirstModuleSection = true;
          moduleContentBuffer.writeln(line);
        }
      }
      // Regular content
      else {
        if (!foundFirstModule) {
          // Before first module = course overview
          courseOverviewBuffer.writeln(line);
        } else if (currentModuleTitle != null) {
          if (foundFirstModuleSection) {
            moduleContentBuffer.writeln(line);
          } else {
            moduleOverviewBuffer.writeln(line);
          }
        }
      }
    }

    // Add last module
    if (currentModuleTitle != null) {
      final contentStr = moduleContentBuffer.toString();
      final parsedQuestions = _parseQuestionsFromContent(contentStr);
      final contentWithoutQuestions = _removeQuestionsSection(contentStr);

      modules.add(ModuleContent(
        title: currentModuleTitle,
        overview: moduleOverviewBuffer.toString().trim(),
        content: contentWithoutQuestions.trim(),
        questions: parsedQuestions,
      ));
    }

    return ParsedCourse(
      title: courseTitle,
      overview: courseOverviewBuffer.toString().trim(),
      modules: modules,
    );
  }

  /// Parses questions from the ### Questions section of module content.
  static List<ValidationQuestion> _parseQuestionsFromContent(String content) {
    final questions = <ValidationQuestion>[];

    // Find the Questions section
    final questionsMatch = RegExp(r'### Questions\s*\n([\s\S]*?)(?=###|$)', caseSensitive: false)
        .firstMatch(content);

    if (questionsMatch == null) return questions;

    final questionsSection = questionsMatch.group(1) ?? '';

    // Parse numbered questions: "1. Question text?"
    final questionPattern = RegExp(r'(\d+)\.\s+([^\n]+(?:\n(?!\d+\.|\s*-\s*\[).*)*)', multiLine: true);

    for (final match in questionPattern.allMatches(questionsSection)) {
      final questionText = match.group(2)?.trim() ?? '';
      if (questionText.isEmpty) continue;

      // Find options for this question (lines starting with "   - [ ]" or "   - [x]")
      final startIndex = match.end;
      final nextQuestionMatch = questionPattern.firstMatch(questionsSection.substring(startIndex));
      final endIndex = nextQuestionMatch != null
          ? startIndex + nextQuestionMatch.start
          : questionsSection.length;

      final optionsSection = questionsSection.substring(match.start, endIndex);
      final options = <String>[];
      int correctIndex = 0;

      // Parse checkbox options: "   - [ ] Option" or "   - [x] Option"
      final optionPattern = RegExp(r'-\s*\[([ xX])\]\s*(.+)');
      for (final optionMatch in optionPattern.allMatches(optionsSection)) {
        final isCorrect = optionMatch.group(1)?.toLowerCase() == 'x';
        final optionText = optionMatch.group(2)?.trim() ?? '';

        if (isCorrect) {
          correctIndex = options.length;
        }
        options.add(optionText);
      }

      if (options.isNotEmpty) {
        questions.add(ValidationQuestion(
          question: questionText,
          options: options,
          correctIndex: correctIndex,
        ));
      }
    }

    return questions;
  }

  /// Removes the ### Questions section from content for display.
  static String _removeQuestionsSection(String content) {
    return content.replaceAll(
      RegExp(r'### Questions\s*\n[\s\S]*?(?=###|$)', caseSensitive: false),
      '',
    );
  }

  /// Convenience method to just get modules.
  static List<ModuleContent> parseModules(String markdown) {
    return parseCourse(markdown).modules;
  }

  /// Backwards compatibility alias
  static List<ModuleContent> parseSessions(String markdown) => parseModules(markdown);

  /// Parses the final exam from markdown content.
  /// Exam section starts with "## Exam" or "## Final Exam"
  static ExamContent? parseExam(String markdown) {
    // Match ## Exam or ## Final Exam
    final examMatch = RegExp(r'## (?:Final )?Exam\s*\n([\s\S]*?)(?=## |$)', caseSensitive: false)
        .firstMatch(markdown);

    if (examMatch == null) return null;

    final examSection = examMatch.group(1) ?? '';
    final questions = <ExamQuestion>[];

    // Parse numbered questions with checkbox options (same format as module questions)
    final questionPattern = RegExp(r'(\d+)\.\s+([^\n]+(?:\n(?!\d+\.|\s*-\s*\[).*)*)', multiLine: true);

    for (final match in questionPattern.allMatches(examSection)) {
      final questionText = match.group(2)?.trim() ?? '';
      if (questionText.isEmpty) continue;

      // Find options for this question
      final startIndex = match.end;
      final nextQuestionMatch = questionPattern.firstMatch(examSection.substring(startIndex));
      final endIndex = nextQuestionMatch != null
          ? startIndex + nextQuestionMatch.start
          : examSection.length;

      final optionsSection = examSection.substring(match.start, endIndex);
      final options = <String>[];
      int correctIndex = 0;

      // Parse checkbox options
      final optionPattern = RegExp(r'-\s*\[([ xX])\]\s*(.+)');
      for (final optionMatch in optionPattern.allMatches(optionsSection)) {
        final isCorrect = optionMatch.group(1)?.toLowerCase() == 'x';
        final optionText = optionMatch.group(2)?.trim() ?? '';

        if (isCorrect) {
          correctIndex = options.length;
        }
        options.add(optionText);
      }

      if (options.isNotEmpty) {
        questions.add(ExamQuestion(
          question: questionText,
          options: options,
          correctIndex: correctIndex,
        ));
      }
    }

    return ExamContent(questions: questions);
  }

  /// Extracts cross-reference links from markdown.
  /// Returns a list of (displayText, courseId) tuples.
  static List<CrossReference> extractCrossReferences(String markdown) {
    final refs = <CrossReference>[];
    final pattern = RegExp(r'\[([^\]]+)\]\(egopedia://course/([^)]+)\)');

    for (final match in pattern.allMatches(markdown)) {
      refs.add(CrossReference(
        displayText: match.group(1) ?? '',
        courseId: match.group(2) ?? '',
      ));
    }

    return refs;
  }
}

/// Represents a single module's content.
class ModuleContent {
  final String title;
  final String overview;
  final String content;
  final List<ValidationQuestion> questions;

  const ModuleContent({
    required this.title,
    this.overview = '',
    required this.content,
    this.questions = const [],
  });

  /// Returns true if this module has overview text.
  bool get hasOverview => overview.isNotEmpty;
}

/// Backwards compatibility alias
typedef SessionContent = ModuleContent;

/// Represents a validation question within a session.
class ValidationQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  const ValidationQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

/// Represents the final exam content.
class ExamContent {
  final List<ExamQuestion> questions;

  const ExamContent({required this.questions});
}

/// Represents an exam question.
class ExamQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  const ExamQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

/// Represents a cross-reference to another course.
class CrossReference {
  final String displayText;
  final String courseId;

  const CrossReference({
    required this.displayText,
    required this.courseId,
  });
}
