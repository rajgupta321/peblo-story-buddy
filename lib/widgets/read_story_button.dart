import 'package:flutter/material.dart';

import '../models/app_status.dart';
import 'peblo_tokens.dart';

class ReadStoryButton extends StatelessWidget {
  final NarrationStatus status;
  final VoidCallback onPressed;
  final VoidCallback onRetry;

  const ReadStoryButton({
    super.key,
    required this.status,
    required this.onPressed,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (status == NarrationStatus.error) {
      return _buildButton(
        label: "Couldn't read the story. Tap to try again!",
        icon: Icons.refresh_rounded,
        color: PebloTokens.emberCoral,
        onTap: onRetry,
      );
    }

    final isLoading = status == NarrationStatus.loading;
    final isPlaying = status == NarrationStatus.playing;
    final isDone = status == NarrationStatus.finished;

    final label = switch (status) {
      NarrationStatus.loading => 'Getting ready...',
      NarrationStatus.playing => 'Reading aloud...',
      NarrationStatus.finished => 'All read!',
      _ => 'Read Me a Story',
    };

    return _buildButton(
      label: label,
      icon: isPlaying ? Icons.volume_up_rounded : Icons.menu_book_rounded,
      color: PebloTokens.pipGearBlue,
      onTap: (isLoading || isPlaying || isDone) ? null : onPressed,
      leading: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation(Colors.white),
              ),
            )
          : null,
    );
  }

  Widget _buildButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onTap,
    Widget? leading,
  }) {
    return AnimatedContainer(
      duration: PebloTokens.motionQuick,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: color.withOpacity(0.7),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PebloTokens.radiusButton),
          ),
          elevation: 6,
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            leading ?? Icon(icon, size: 22),
            const SizedBox(width: 10),
            Text(label),
          ],
        ),
      ),
    );
  }
}
