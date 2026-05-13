import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/core/audio/sound_library.dart';
import 'package:focusflow/domain/entities/mixer_channel.dart';
import 'package:focusflow/domain/entities/sound.dart';
import 'package:focusflow/features/paywall/paywall_screen.dart';
import 'package:focusflow/features/paywall/premium_controller.dart';
import 'package:focusflow/features/sounds/mixer_controller.dart';

class SoundsScreen extends ConsumerWidget {
  const SoundsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MixerState mixer = ref.watch(mixerControllerProvider);
    final bool isPremium = ref.watch(premiumControllerProvider).isPremium;
    final int limit = MixerState.limitFor(isPremium: isPremium);
    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.medium(
          title: const Text('Sounds'),
          centerTitle: false,
          actions: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(child: Text('${mixer.length}/$limit')),
            ),
          ],
        ),
        if (mixer.channels.isNotEmpty)
          SliverToBoxAdapter(
            child: _ActiveMixer(channels: mixer.channels),
          ),
        const SliverToBoxAdapter(
          child: _SectionTitle('Free Sounds'),
        ),
        const _SoundsGrid(sounds: SoundLibrary.free),
        const SliverToBoxAdapter(
          child: _SectionTitle('Premium Sounds'),
        ),
        const _SoundsGrid(sounds: SoundLibrary.premium),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _ActiveMixer extends ConsumerWidget {
  const _ActiveMixer({required this.channels});

  final List<MixerChannel> channels;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: channels.map((MixerChannel c) {
            return ListTile(
              dense: true,
              leading: IconButton(
                icon: Icon(c.muted ? Icons.volume_off : Icons.volume_up),
                onPressed: () => ref
                    .read(mixerControllerProvider.notifier)
                    .setMuted(c.sound.id, muted: !c.muted),
              ),
              title: Text(c.sound.name),
              subtitle: Slider(
                value: c.volume.clamp(0.0, 1.0),
                onChanged: (double v) => ref
                    .read(mixerControllerProvider.notifier)
                    .setVolume(c.sound.id, v),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => ref
                    .read(mixerControllerProvider.notifier)
                    .remove(c.sound.id),
              ),
            );
          }).toList(growable: false),
        ),
      ),
    );
  }
}

class _SoundsGrid extends ConsumerWidget {
  const _SoundsGrid({required this.sounds});

  final List<Sound> sounds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MixerState mixer = ref.watch(mixerControllerProvider);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 180,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.1,
        ),
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) {
            final Sound s = sounds[index];
            final bool active =
                mixer.channels.any((MixerChannel c) => c.sound.id == s.id);
            return _SoundCard(sound: s, active: active);
          },
          childCount: sounds.length,
        ),
      ),
    );
  }
}

class _SoundCard extends ConsumerWidget {
  const _SoundCard({required this.sound, required this.active});

  final Sound sound;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        final bool ok =
            await ref.read(mixerControllerProvider.notifier).toggle(sound);
        if (!ok && context.mounted) {
          // Either premium-only or limit reached. The most actionable
          // response for both is to open the paywall.
          if (sound.isPremium) {
            await PaywallScreen.show(context);
          } else if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Mixer is full — remove a sound first.'),
              ),
            );
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: active
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? scheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(_iconFor(sound), color: scheme.primary),
                const Spacer(),
                if (sound.isPremium)
                  Icon(Icons.workspace_premium,
                      size: 18, color: scheme.tertiary),
              ],
            ),
            const Spacer(),
            Text(
              sound.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              sound.category.name,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(Sound s) {
    switch (s.category) {
      case SoundCategory.nature:
        return Icons.water_drop_outlined;
      case SoundCategory.urban:
        return Icons.local_cafe_outlined;
      case SoundCategory.abstract:
        return Icons.blur_on;
      case SoundCategory.musical:
        return Icons.music_note_outlined;
      case SoundCategory.focus:
        return Icons.psychology_outlined;
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
