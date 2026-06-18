import '../models/app_status.dart';
import '../models/quiz_question.dart';

class StoryBuddyState {
  final NarrationStatus narrationStatus;
  final QuizStatus quizStatus;
  final QuizQuestion? quizQuestion;
  final String? selectedOption;
  final int wrongAttempts;

  const StoryBuddyState({
    this.narrationStatus = NarrationStatus.idle,
    this.quizStatus = QuizStatus.hidden,
    this.quizQuestion,
    this.selectedOption,
    this.wrongAttempts = 0,
  });

  int get shakeSignal => wrongAttempts;

  StoryBuddyState copyWith({
    NarrationStatus? narrationStatus,
    QuizStatus? quizStatus,
    QuizQuestion? quizQuestion,
    String? selectedOption,
    int? wrongAttempts,
  }) {
    return StoryBuddyState(
      narrationStatus: narrationStatus ?? this.narrationStatus,
      quizStatus: quizStatus ?? this.quizStatus,
      quizQuestion: quizQuestion ?? this.quizQuestion,
      selectedOption: selectedOption ?? this.selectedOption,
      wrongAttempts: wrongAttempts ?? this.wrongAttempts,
    );
  }
}
