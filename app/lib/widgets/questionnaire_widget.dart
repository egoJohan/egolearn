import 'package:flutter/material.dart';

/// A question with options for the questionnaire.
class Question {
  final String text;
  final List<String> options;
  final int correctIndex;

  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
  });
}

/// Result of submitting a questionnaire.
class QuestionnaireResult {
  final int totalQuestions;
  final int correctAnswers;
  final List<int> wrongQuestionIndices;

  const QuestionnaireResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongQuestionIndices,
  });

  bool get allCorrect => wrongQuestionIndices.isEmpty;
  double get score => totalQuestions > 0 ? correctAnswers / totalQuestions : 0;
}

/// A widget that displays a list of questions with radio button options
/// and a submit button.
class QuestionnaireWidget extends StatefulWidget {
  final List<Question> questions;
  final String title;
  final String submitButtonText;
  final void Function(QuestionnaireResult result)? onSubmit;

  const QuestionnaireWidget({
    super.key,
    required this.questions,
    this.title = 'Questions',
    this.submitButtonText = 'Submit',
    this.onSubmit,
  });

  @override
  State<QuestionnaireWidget> createState() => _QuestionnaireWidgetState();
}

class _QuestionnaireWidgetState extends State<QuestionnaireWidget> {
  late Map<int, int?> _selectedAnswers;

  @override
  void initState() {
    super.initState();
    _selectedAnswers = {};
  }

  @override
  void didUpdateWidget(QuestionnaireWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.questions != widget.questions) {
      _selectedAnswers = {};
    }
  }

  void _handleSubmit() {
    final wrongIndices = <int>[];
    int correctCount = 0;

    for (var i = 0; i < widget.questions.length; i++) {
      final selected = _selectedAnswers[i];
      if (selected == widget.questions[i].correctIndex) {
        correctCount++;
      } else {
        wrongIndices.add(i);
      }
    }

    final result = QuestionnaireResult(
      totalQuestions: widget.questions.length,
      correctAnswers: correctCount,
      wrongQuestionIndices: wrongIndices,
    );

    widget.onSubmit?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.quiz,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...widget.questions.asMap().entries.map((entry) {
              final questionIndex = entry.key;
              final question = entry.value;
              return _buildQuestion(context, questionIndex, question);
            }),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _handleSubmit,
                child: Text(widget.submitButtonText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context, int questionIndex, Question question) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${questionIndex + 1}. ${question.text}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          ...question.options.asMap().entries.map((entry) {
            final optionIndex = entry.key;
            final optionText = entry.value;

            return InkWell(
              onTap: () {
                setState(() {
                  _selectedAnswers[questionIndex] = optionIndex;
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Radio<int>(
                        value: optionIndex,
                        groupValue: _selectedAnswers[questionIndex],
                        onChanged: (value) {
                          setState(() {
                            _selectedAnswers[questionIndex] = value;
                          });
                        },
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(optionText),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
