class QuizQuestion {
  final String question;
  final List<String> options;
  final String answer;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answer,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final question = json['question'];
    final optionsRaw = json['options'];
    final answer = json['answer'];

    if (question is! String || question.trim().isEmpty) {
      throw const FormatException(
          'Quiz payload missing a valid "question" string.');
    }
    if (optionsRaw is! List || optionsRaw.length < 2) {
      throw const FormatException(
          'Quiz payload must include at least 2 "options".');
    }
    final options = optionsRaw.map((e) => e.toString()).toList();

    if (answer is! String || !options.contains(answer)) {
      throw const FormatException(
          'Quiz payload "answer" must match one of the "options".');
    }

    return QuizQuestion(
      question: question,
      options: options,
      answer: answer,
    );
  }

  bool isCorrect(String selectedOption) => selectedOption == answer;
}
