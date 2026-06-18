import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_status.dart';
import '../services/quiz_service.dart';
import '../services/tts_service.dart';
import 'story_buddy_state.dart';

final storyBuddyProvider =
    NotifierProvider<StoryBuddyNotifier, StoryBuddyState>(
  StoryBuddyNotifier.new,
);

class StoryBuddyNotifier extends Notifier<StoryBuddyState> {
  late final TtsService _ttsService;
  late final QuizService _quizService;

  static const String storyText =
      "Once upon a time, a clever little robot named Pip lost his "
      "shiny blue gear in the Whispering Woods...";

  bool _ttsInitialized = false;

  @override
  StoryBuddyState build() {
    _ttsService = TtsService();
    _quizService = const QuizService();

    ref.onDispose(() {
      _ttsService.dispose();
    });

    return const StoryBuddyState();
  }

  Future<void> _ensureTtsInitialized() async {
    if (_ttsInitialized) return;

    await _ttsService.init();
    _ttsInitialized = true;
  }

  Future<void> readStory() async {
    if (state.narrationStatus == NarrationStatus.loading ||
        state.narrationStatus == NarrationStatus.playing) {
      return;
    }

    state = state.copyWith(
      narrationStatus: NarrationStatus.loading,
    );

    try {
      await _ensureTtsInitialized();
    } catch (_) {
      state = state.copyWith(
        narrationStatus: NarrationStatus.error,
      );
      return;
    }

    state = state.copyWith(
      narrationStatus: NarrationStatus.playing,
    );

    final success = await _ttsService.speak(storyText);

    if (success) {
      state = state.copyWith(
        narrationStatus: NarrationStatus.finished,
      );

      await _loadQuiz();
    } else {
      state = state.copyWith(
        narrationStatus: NarrationStatus.error,
      );
    }
  }

  Future<void> retryNarration() async {
    state = state.copyWith(
      narrationStatus: NarrationStatus.idle,
    );

    await readStory();
  }

  Future<void> _loadQuiz() async {
    state = state.copyWith(
      quizStatus: QuizStatus.loading,
    );

    try {
      final question = await _quizService.fetchQuestion();

      state = state.copyWith(
        quizQuestion: question,
        quizStatus: QuizStatus.answering,
      );
    } catch (_) {
      state = state.copyWith(
        quizStatus: QuizStatus.error,
      );
    }
  }

  Future<void> retryLoadQuiz() async {
    await _loadQuiz();
  }

  void selectOption(String option) {
    if (state.quizQuestion == null) return;

    if (state.quizStatus == QuizStatus.correct) return;

    if (state.quizQuestion!.isCorrect(option)) {
      state = state.copyWith(
        selectedOption: option,
        quizStatus: QuizStatus.correct,
      );
    } else {
      state = state.copyWith(
        selectedOption: option,
        wrongAttempts: state.wrongAttempts + 1,
      );
    }
  }

  void resetForNewStory() {
    state = const StoryBuddyState();
  }
}
