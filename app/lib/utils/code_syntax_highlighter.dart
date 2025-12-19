import 'package:flutter/material.dart';
import 'package:flutter_highlighter/themes/github.dart';
import 'package:flutter_highlighter/themes/atom-one-dark.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:highlighter/highlighter.dart' show highlight, Node;

/// Syntax highlighter for code blocks using the highlighter package.
class CodeSyntaxHighlighter extends SyntaxHighlighter {
  final bool isDark;
  final Map<String, TextStyle> _theme;

  CodeSyntaxHighlighter({required this.isDark})
      : _theme = isDark ? atomOneDarkTheme : githubTheme;

  @override
  TextSpan format(String source) {
    final baseStyle = TextStyle(
      fontFamily: 'RobotoMono',
      fontSize: 12,
      height: 1.4,
      color: _theme['root']?.color ?? (isDark ? Colors.white70 : Colors.black87),
    );

    try {
      // Detect language from code patterns
      final language = _detectLanguage(source);
      final result = highlight.parse(source, language: language);
      final nodes = result.nodes;
      if (nodes == null || nodes.isEmpty) {
        return TextSpan(text: source, style: baseStyle);
      }
      return TextSpan(
        style: baseStyle,
        children: _convert(nodes),
      );
    } catch (e) {
      return TextSpan(text: source, style: baseStyle);
    }
  }

  /// Detect language from code patterns.
  String _detectLanguage(String source) {
    // Dart
    if (source.contains("import 'package:") ||
        source.contains('void main()') ||
        RegExp(r'\bfinal\s+\w+\s*=').hasMatch(source) ||
        (RegExp(r'\bvar\s+\w+\s*=').hasMatch(source) && source.contains(';'))) {
      return 'dart';
    }
    // Python
    if (source.contains('def ') ||
        (source.contains('import ') && !source.contains(';')) ||
        source.contains('print(') ||
        source.contains('self.')) {
      return 'python';
    }
    // JavaScript/TypeScript
    if (source.contains('const ') ||
        source.contains('let ') ||
        source.contains('function ') ||
        source.contains('=>') ||
        source.contains('console.log')) {
      return 'javascript';
    }
    // JSON
    if (source.trim().startsWith('{') && source.contains('":')) {
      return 'json';
    }
    // SQL
    if (RegExp(r'\b(SELECT|INSERT|UPDATE|DELETE|FROM|WHERE)\b', caseSensitive: false)
        .hasMatch(source)) {
      return 'sql';
    }
    // XML/HTML
    if (source.contains('</') || source.contains('/>')) {
      return 'xml';
    }
    // Bash
    if (source.startsWith('#!') ||
        source.contains('\$ ') ||
        RegExp(r'^(echo|cd|ls|mkdir|rm|cp|mv|cat|grep)\s', multiLine: true).hasMatch(source)) {
      return 'bash';
    }
    return 'plaintext';
  }

  List<TextSpan> _convert(List<Node> nodes) {
    List<TextSpan> spans = [];
    var currentSpans = spans;
    List<List<TextSpan>> stack = [];

    void traverse(Node node) {
      if (node.value != null) {
        currentSpans.add(node.className == null
            ? TextSpan(text: node.value)
            : TextSpan(text: node.value, style: _theme[node.className!]));
      } else if (node.children != null) {
        List<TextSpan> tmp = [];
        currentSpans.add(TextSpan(
          children: tmp,
          style: node.className != null ? _theme[node.className!] : null,
        ));
        stack.add(currentSpans);
        currentSpans = tmp;

        for (final child in node.children!) {
          traverse(child);
        }
        currentSpans = stack.isEmpty ? spans : stack.removeLast();
      }
    }

    for (var node in nodes) {
      traverse(node);
    }

    return spans;
  }
}
