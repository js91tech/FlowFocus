import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/app/providers.dart';
import 'package:focusflow/domain/entities/focus_session.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<FocusSession> sessions =
        ref.watch(sessionRepositoryProvider).all();
    final Duration weekly =
        ref.watch(sessionRepositoryProvider).totalFocusThisWeek();
    final int streak = ref.watch(sessionRepositoryProvider).currentStreak();
    final int totalSessions =
        sessions.where((FocusSession s) => s.completed).length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        const _SectionHeader('This week'),
        Row(
          children: <Widget>[
            Expanded(
              child: _StatTile(
                label: 'Focus hours',
                value: '${(weekly.inMinutes / 60).toStringAsFixed(1)} h',
                icon: Icons.timer_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                label: 'Streak',
                value: '$streak day${streak == 1 ? '' : 's'}',
                icon: Icons.local_fire_department_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _StatTile(
          label: 'Completed sessions (all time)',
          value: '$totalSessions',
          icon: Icons.check_circle_outline,
        ),
        const SizedBox(height: 24),
        const _SectionHeader('Recent sessions'),
        if (sessions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text('Complete a focus session to see stats')),
          )
        else
          ...sessions.reversed.take(20).map(
                (FocusSession s) => Card(
                  child: ListTile(
                    leading: Icon(
                      s.completed ? Icons.check_circle : Icons.cancel,
                      color: s.completed ? Colors.green : Colors.red,
                    ),
                    title: Text(
                      '${s.plannedDuration.inMinutes} min '
                      '${s.completed ? 'completed' : 'skipped'}',
                    ),
                    subtitle: Text(_formatDateTime(s.startedAt)),
                  ),
                ),
              ),
      ],
    );
  }

  static String _formatDateTime(DateTime d) {
    final String date =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final String time =
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
