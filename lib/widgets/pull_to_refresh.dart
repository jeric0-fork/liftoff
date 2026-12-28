import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../stores/config_store.dart';
import '../util/observer_consumers.dart';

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
    return ObserverBuilder<ConfigStore>(
      builder: (context, store) {
        final flat = store.flatPullToRefresh;
        // Flat, low-key refresh cue with no haptics to avoid OLED flash and slot-machine feedback.
        return RefreshIndicator(
          elevation: flat ? 0 : 2,
          displacement: flat ? 32 : 40,
          backgroundColor: flat ? Theme.of(context).canvasColor : null,
          color: flat
              ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.75)
              : null,
          onRefresh: () async {
            if (!flat) {
              await HapticFeedback.mediumImpact();
            }
            await onRefresh();
          },
          child: child,
        );
      },
    );
  }
}
