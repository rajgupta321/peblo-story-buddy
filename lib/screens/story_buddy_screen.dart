import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_status.dart';
import '../providers/story_buddy_provider.dart';
import '../providers/story_buddy_state.dart';
import '../widgets/peblo_tokens.dart';
import '../widgets/pip_buddy.dart';
import '../widgets/quiz_card.dart';
import '../widgets/quiz_status_card.dart';
import '../widgets/read_story_button.dart';
import '../widgets/story_card.dart';
import '../widgets/success_celebration.dart';

class StoryBuddyScreen extends ConsumerWidget {
  const StoryBuddyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(storyBuddyProvider);
    final notifier = ref.read(storyBuddyProvider.notifier);

    return Scaffold(
      body: Container(
        decoration:
            const BoxDecoration(gradient: PebloTokens.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              children: [
                Text(
                  'Story Time with Pip',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                PipBuddy(mood: _moodFor(state)),
                const SizedBox(height: 22),
                StoryCard(
                  text: StoryBuddyNotifier.storyText,
                  isNarrating: state.narrationStatus == NarrationStatus.playing,
                ),
                const SizedBox(height: 22),
                ReadStoryButton(
                  status: state.narrationStatus,
                  onPressed: notifier.readStory,
                  onRetry: notifier.retryNarration,
                ),
                const SizedBox(height: 26),
                AnimatedSwitcher(
                  duration: PebloTokens.motionMedium,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.08),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOut,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: _buildQuizArea(
                    context,
                    state,
                    notifier,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PipMood _moodFor(StoryBuddyState state) {
    if (state.quizStatus == QuizStatus.correct) {
      return PipMood.happy;
    }

    if (state.narrationStatus == NarrationStatus.error ||
        state.quizStatus == QuizStatus.error) {
      return PipMood.sad;
    }

    if (state.narrationStatus == NarrationStatus.playing) {
      return PipMood.listening;
    }

    return PipMood.idle;
  }

  Widget _buildQuizArea(
    BuildContext context,
    StoryBuddyState state,
    StoryBuddyNotifier notifier,
  ) {
    switch (state.quizStatus) {
      case QuizStatus.hidden:
        return const SizedBox(
          key: ValueKey('quiz-hidden'),
        );

      case QuizStatus.loading:
        return const KeyedSubtree(
          key: ValueKey('quiz-loading'),
          child: QuizStatusCard(
            isError: false,
          ),
        );

      case QuizStatus.error:
        return KeyedSubtree(
          key: const ValueKey('quiz-error'),
          child: QuizStatusCard(
            isError: true,
            onRetry: notifier.retryLoadQuiz,
          ),
        );

      case QuizStatus.answering:
        return KeyedSubtree(
          key: const ValueKey('quiz-answering'),
          child: QuizCard(
            question: state.quizQuestion!,
            selectedOption: state.selectedOption,
            isCorrect: false,
            shakeSignal: state.shakeSignal,
            onSelect: notifier.selectOption,
          ),
        );

      case QuizStatus.correct:
        return KeyedSubtree(
          key: const ValueKey('quiz-correct'),
          child: Column(
            children: [
              QuizCard(
                question: state.quizQuestion!,
                selectedOption: state.selectedOption,
                isCorrect: true,
                shakeSignal: state.shakeSignal,
                onSelect: notifier.selectOption,
              ),
              const SizedBox(height: 18),
              SuccessCelebration(
                onReadAnother: notifier.resetForNewStory,
              ),
            ],
          ),
        );
    }
  }
}
