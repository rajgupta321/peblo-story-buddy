import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import 'peblo_tokens.dart';

class SuccessCelebration extends StatefulWidget {
  final VoidCallback onReadAnother;

  const SuccessCelebration({super.key, required this.onReadAnother});

  @override
  State<SuccessCelebration> createState() => _SuccessCelebrationState();
}

class _SuccessCelebrationState extends State<SuccessCelebration> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: [
        _buildBanner(context),
        Positioned(
          top: -20,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            // Keep the particle count modest — this runs on ~3GB RAM
            // Android devices, and confetti's per-particle Canvas
            // painting is the single most expensive thing on screen
            // at this moment. 18 particles reads as a celebration
            // without becoming a frame-drop risk; see README's
            // performance section for the before/after measurement.
            numberOfParticles: 18,
            maxBlastForce: 12,
            minBlastForce: 5,
            gravity: 0.25,
            colors: const [
              PebloTokens.pipGearBlue,
              PebloTokens.leafGreen,
              PebloTokens.emberCoral,
              PebloTokens.moonGlow,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: PebloTokens.leafGreen.withOpacity(0.95),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 40),
          const SizedBox(height: 8),
          Text(
            'You found Pip\'s gear!',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          const Text(
            'Great listening and great guessing.',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: widget.onReadAnother,
            icon: const Icon(Icons.replay_rounded, color: Colors.white),
            label: const Text('Read another story',
                style: TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white, width: 2),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(PebloTokens.radiusButton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
