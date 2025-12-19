# Session Notes

## Code Syntax Highlighting Implementation

### Working Implementation
- File: `app/lib/utils/code_syntax_highlighter.dart`
- Uses `flutter_highlighter` package with themes (`github` for light, `atom-one-dark` for dark)
- Uses `highlighter` package for parsing (`highlight.parse()`)
- Language detection via `_detectLanguage()` pattern matching (NOT autoDetection - that causes errors)
- Implements `SyntaxHighlighter` interface from `flutter_markdown`

### Key Points
- DO NOT use `autoDetection: true` - causes "Lookup failed" errors
- Use explicit language parameter with `highlight.parse(source, language: language)`
- Pattern-based detection for: dart, python, javascript, json, sql, xml, bash

### MarkdownBody Configuration
```dart
MarkdownBody(
  syntaxHighlighter: CodeSyntaxHighlighter(
    isDark: Theme.of(context).brightness == Brightness.dark,
  ),
  styleSheet: MarkdownStyleSheet(
    codeblockPadding: const EdgeInsets.all(12),
    codeblockDecoration: BoxDecoration(
      color: isDark ? const Color(0xFF282c34) : const Color(0xFFF6F8FA),
      borderRadius: BorderRadius.circular(8),
    ),
  ),
)
```

### Dependencies (pubspec.yaml)
- flutter_markdown: ^0.6.18+2
- flutter_highlighter: ^0.1.1
- markdown: ^7.2.2

### Known Issues
- `autoDetection: true` causes crashes
- Custom `builders` for 'pre' or 'code' cause assertion failures in flutter_markdown
- Stick to `syntaxHighlighter` parameter only
