import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PullToRefresh extends StatelessWidget {
  final RefreshCallback onRefresh;
  final Widget child;

  const PullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Flat, low-key refresh cue to avoid harsh OLED flash/bounce.
    return RefreshIndicator(
      elevation: 0,
      displacement: 32,
      backgroundColor: Theme.of(context).canvasColor,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.75),
      onRefresh: () async {
        await HapticFeedback.mediumImpact();
        await onRefresh();
      },
      child: child,
    );
  }
}
