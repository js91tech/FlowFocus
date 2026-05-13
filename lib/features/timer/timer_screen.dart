import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/domain/entities/session_phase.dart';
import 'package:focusflow/domain/entities/timer_state.dart';
import 'package:focusflow/features/timer/timer_controller.dart';

class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TimerState state = ref.watch(timerControllerProvider);
    final TimerController controller =
        ref.read(timerControllerProvider.notifier);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          _PhaseChip(phase: state.phase),
          const SizedBox(height: 32),
          AspectRatio(
            aspectRatio: 1,
            child: _CircularTimer(state: state),
          ),
          const SizedBox(height: 24),
          Text(
            'Cycles completed: ${state.completedFocusCycles}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 32),
          _Controls(state: state, controller: controller),
        ],
      ),
    );
  }
}

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({required this.phase});

  final SessionPhase phase;

  @override
  Widget build(BuildContext context) {
    final String label;
    final IconData icon;
    switch (phase) {
      case SessionPhase.idle:
        label = 'Ready';
        icon = Icons.play_circle_outline;
      case SessionPhase.focus:
        label = 'Focus';
        icon = Icons.center_focus_strong;
      case SessionPhase.shortBreak:
        label = 'Short break';
        icon = Icons.local_cafe_outlined;
      case SessionPhase.longBreak:
        label = 'Long break';
        icon = Icons.self_improvement;
    }
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

class _CircularTimer extends StatelessWidget {
  const _CircularTimer({required this.state});

  final TimerState state;

  String _format(Duration d) {
    final Duration safe = d < Duration.zero ? Duration.zero : d;
    final String mm = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
    final String ss = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
    final int hours = safe.inHours;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$mm:$ss';
    }
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        SizedBox.expand(
          child: CircularProgressIndicator(
            value: 1 - state.progress,
            strokeWidth: 10,
            backgroundColor: scheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              _format(state.remaining),
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
            ),
            Text(
              state.isRunning ? 'Running' : 'Paused',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.state, required this.controller});

  final TimerState state;
  final TimerController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        IconButton.filledTonal(
          onPressed: state.phase == SessionPhase.idle ? null : controller.reset,
          icon: const Icon(Icons.restart_alt),
          tooltip: 'Reset',
        ),
        FilledButton.icon(
          onPressed: state.isRunning ? controller.pause : controller.start,
          icon: Icon(state.isRunning ? Icons.pause : Icons.play_arrow),
          label: Text(state.isRunning ? 'Pause' : 'Start'),
        ),
        IconButton.filledTonal(
          onPressed: state.phase == SessionPhase.idle ? null : controller.skip,
          icon: const Icon(Icons.skip_next),
          tooltip: 'Skip phase',
        ),
      ],
    );
  }
}
