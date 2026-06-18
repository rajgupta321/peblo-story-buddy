import 'package:flutter/material.dart';

import 'peblo_tokens.dart';

class StoryCard extends StatelessWidget {
  final String text;
  final bool isNarrating;

  const StoryCard({super.key, required this.text, this.isNarrating = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: PebloTokens.motionMedium,
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: PebloTokens.cardCream,
        borderRadius: BorderRadius.circular(PebloTokens.radiusCard),
        border: Border.all(
          color: isNarrating ? PebloTokens.pipGearBlue : Colors.transparent,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isNarrating)
            Padding(
              padding: const EdgeInsets.only(right: 10, top: 4),
              child: _NarratingPulse(),
            ),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiny pulsing dot indicating "this is being read right now" — cheap
/// to animate (single opacity tween, no layout passes) so it stays
/// smooth even on modest hardware.
class _NarratingPulse extends StatefulWidget {
  @override
  State<_NarratingPulse> createState() => _NarratingPulseState();
}

class _NarratingPulseState extends State<_NarratingPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.3, end: 1.0).animate(_controller),
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: PebloTokens.pipGearBlue,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
