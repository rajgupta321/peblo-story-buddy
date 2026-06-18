import 'package:flutter/material.dart';

import 'peblo_tokens.dart';

class QuizStatusCard extends StatelessWidget {
  final bool isError;
  final VoidCallback? onRetry;

  const QuizStatusCard({super.key, this.isError = false, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: PebloTokens.cardCream,
        borderRadius: BorderRadius.circular(PebloTokens.radiusCard),
      ),
      child: isError
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.sentiment_dissatisfied_rounded,
                    color: PebloTokens.emberCoral, size: 36),
                const SizedBox(height: 10),
                Text(
                  "Pip couldn't find the quiz this time.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try again'),
                  style: TextButton.styleFrom(
                      foregroundColor: PebloTokens.pipGearBlue),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: PebloTokens.pipGearBlue,
                  ),
                ),
                SizedBox(height: 12),
                Text('Pip is thinking of a question...'),
              ],
            ),
    );
  }
}
