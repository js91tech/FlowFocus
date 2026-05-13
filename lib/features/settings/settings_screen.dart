import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focusflow/app/providers.dart';
import 'package:focusflow/domain/entities/timer_settings.dart';
import 'package:focusflow/features/paywall/paywall_screen.dart';
import 'package:focusflow/features/paywall/premium_controller.dart';
import 'package:focusflow/features/settings/theme_controller.dart';
import 'package:focusflow/features/timer/timer_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode mode = ref.watch(themeModeProvider);
    final TimerSettings settings =
        ref.watch(timerControllerProvider).settings;
    final bool isPremium = ref.watch(premiumControllerProvider).isPremium;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: <Widget>[
        const _SectionHeader('Subscription'),
        ListTile(
          leading: const Icon(Icons.workspace_premium),
          title: Text(isPremium ? 'Premium active' : 'Upgrade to Premium'),
          subtitle: Text(
            isPremium
                ? 'Thanks for supporting FocusFlow!'
                : 'AI soundscapes, 50+ sounds, no ads',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => PaywallScreen.show(context),
        ),
        const Divider(),
        const _SectionHeader('Appearance'),
        RadioListTile<ThemeMode>(
          title: const Text('Follow system'),
          value: ThemeMode.system,
          groupValue: mode,
          onChanged: (ThemeMode? v) =>
              v == null ? null : ref.read(themeModeProvider.notifier).setMode(v),
        ),
        RadioListTile<ThemeMode>(
          title: const Text('Light'),
          value: ThemeMode.light,
          groupValue: mode,
          onChanged: (ThemeMode? v) =>
              v == null ? null : ref.read(themeModeProvider.notifier).setMode(v),
        ),
        RadioListTile<ThemeMode>(
          title: const Text('Dark'),
          value: ThemeMode.dark,
          groupValue: mode,
          onChanged: (ThemeMode? v) =>
              v == null ? null : ref.read(themeModeProvider.notifier).setMode(v),
        ),
        const Divider(),
        const _SectionHeader('Pomodoro'),
        _DurationPicker(
          label: 'Focus length',
          value: settings.focus,
          options: const <Duration>[
            Duration(minutes: 15),
            Duration(minutes: 25),
            Duration(minutes: 45),
            Duration(minutes: 60),
          ],
          onChanged: (Duration d) => _updateAndPersist(
            ref,
            settings.copyWith(focus: d),
          ),
        ),
        _DurationPicker(
          label: 'Short break',
          value: settings.shortBreak,
          options: const <Duration>[
            Duration(minutes: 3),
            Duration(minutes: 5),
            Duration(minutes: 10),
          ],
          onChanged: (Duration d) => _updateAndPersist(
            ref,
            settings.copyWith(shortBreak: d),
          ),
        ),
        _DurationPicker(
          label: 'Long break',
          value: settings.longBreak,
          options: const <Duration>[
            Duration(minutes: 10),
            Duration(minutes: 15),
            Duration(minutes: 20),
            Duration(minutes: 30),
          ],
          onChanged: (Duration d) => _updateAndPersist(
            ref,
            settings.copyWith(longBreak: d),
          ),
        ),
        SwitchListTile(
          title: const Text('Auto-start next phase'),
          value: settings.autoStartNext,
          onChanged: (bool v) => _updateAndPersist(
            ref,
            settings.copyWith(autoStartNext: v),
          ),
        ),
      ],
    );
  }

  Future<void> _updateAndPersist(
    WidgetRef ref,
    TimerSettings updated,
  ) async {
    ref.read(timerControllerProvider.notifier).updateSettings(updated);
    await ref.read(preferencesRepositoryProvider).setTimerSettings(updated);
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}

class _DurationPicker extends StatelessWidget {
  const _DurationPicker({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final Duration value;
  final List<Duration> options;
  final ValueChanged<Duration> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: options.map((Duration d) {
              final bool selected = d == value;
              return ChoiceChip(
                label: Text('${d.inMinutes} min'),
                selected: selected,
                onSelected: (_) => onChanged(d),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}
