import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../models/quiz_question.dart';
import 'peblo_tokens.dart';

class QuizCard extends StatefulWidget {
  final QuizQuestion question;
  final String? selectedOption;
  final bool isCorrect;
  final int shakeSignal;
  final ValueChanged<String> onSelect;

  const QuizCard({
    super.key,
    required this.question,
    required this.selectedOption,
    required this.isCorrect,
    required this.shakeSignal,
    required this.onSelect,
  });

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  // Tracks the most recently *wrong* option, so only that button shakes
  // — not the whole card indiscriminately, and not a previously-wrong
  // option that's no longer relevant.
  String? _lastWrongOption;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _shakeAnimation = _buildShakeCurve();
  }

  Animation<double> _buildShakeCurve() {
    return TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.linear));
  }

  @override
  void didUpdateWidget(QuizCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new wrong-answer signal arrived — fire the shake + haptic.
    // Using a monotonically increasing counter (shakeSignal) rather
    // than a bool means consecutive wrong taps on the *same* option
    // still replay the animation each time.
    if (widget.shakeSignal != oldWidget.shakeSignal && !widget.isCorrect) {
      _lastWrongOption = widget.selectedOption;
      HapticFeedback.mediumImpact();
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: PebloTokens.cardCream,
        borderRadius: BorderRadius.circular(PebloTokens.radiusCard),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            q.question,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          // `options.length` drives everything below — no hardcoded
          // count, no positional option1/option2 variables.
          ...List.generate(q.options.length, (index) {
            final option = q.options[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _OptionButton(
                label: option,
                state: _stateFor(option),
                shakeAnimation:
                    option == _lastWrongOption ? _shakeAnimation : null,
                onTap: widget.isCorrect ? null : () => widget.onSelect(option),
              ),
            );
          }),
        ],
      ),
    );
  }

  _OptionState _stateFor(String option) {
    if (widget.isCorrect) {
      // Once solved: highlight the correct answer, dim everything else.
      return option == widget.question.answer
          ? _OptionState.correct
          : _OptionState.dimmed;
    }
    if (option == widget.selectedOption && option == _lastWrongOption) {
      return _OptionState.wrong;
    }
    return _OptionState.normal;
  }
}

enum _OptionState { normal, wrong, correct, dimmed }

class _OptionButton extends StatelessWidget {
  final String label;
  final _OptionState state;
  final Animation<double>? shakeAnimation;
  final VoidCallback? onTap;

  const _OptionButton({
    required this.label,
    required this.state,
    required this.shakeAnimation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, borderColor, textColor) = switch (state) {
      _OptionState.normal => (
          Colors.white,
          PebloTokens.duskForestDeep.withOpacity(0.12),
          PebloTokens.duskForestDeep
        ),
      _OptionState.wrong => (
          PebloTokens.emberCoral.withOpacity(0.15),
          PebloTokens.emberCoral,
          PebloTokens.emberCoral
        ),
      _OptionState.correct => (
          PebloTokens.leafGreen.withOpacity(0.2),
          PebloTokens.leafGreen,
          PebloTokens.duskForestDeep
        ),
      _OptionState.dimmed => (
          Colors.white.withOpacity(0.5),
          Colors.transparent,
          PebloTokens.duskForestDeep.withOpacity(0.4)
        ),
    };

    Widget button = AnimatedContainer(
      duration: PebloTokens.motionQuick,
      width: double.infinity,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(PebloTokens.radiusOption),
        child: InkWell(
          borderRadius: BorderRadius.circular(PebloTokens.radiusOption),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PebloTokens.radiusOption),
              border: Border.all(color: borderColor, width: 2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (state == _OptionState.correct)
                  const Icon(Icons.check_circle_rounded,
                      color: PebloTokens.leafGreen),
                if (state == _OptionState.wrong)
                  const Icon(Icons.close_rounded,
                      color: PebloTokens.emberCoral),
              ],
            ),
          ),
        ),
      ),
    );

    if (shakeAnimation != null) {
      return AnimatedBuilder(
        animation: shakeAnimation!,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(shakeAnimation!.value, 0),
            child: child,
          );
        },
        child: button,
      );
    }
    return button;
  }
}
