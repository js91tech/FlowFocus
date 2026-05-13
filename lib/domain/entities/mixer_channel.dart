import 'package:focusflow/domain/entities/sound.dart';
import 'package:meta/meta.dart';

/// A live channel in the ambient sound mixer.
///
/// `volume` is in the range [0.0, 1.0] inclusive. Values outside this
/// range are clamped by the audio engine.
@immutable
class MixerChannel {
  const MixerChannel({
    required this.sound,
    required this.volume,
    required this.muted,
  });

  factory MixerChannel.initial(Sound sound) =>
      MixerChannel(sound: sound, volume: 0.6, muted: false);

  final Sound sound;
  final double volume;
  final bool muted;

  /// Effective gain after taking mute into account.
  double get effectiveVolume => muted ? 0.0 : volume.clamp(0.0, 1.0);

  MixerChannel copyWith({double? volume, bool? muted}) => MixerChannel(
        sound: sound,
        volume: volume ?? this.volume,
        muted: muted ?? this.muted,
      );

  @override
  bool operator ==(Object other) =>
      other is MixerChannel &&
      other.sound == sound &&
      other.volume == volume &&
      other.muted == muted;

  @override
  int get hashCode => Object.hash(sound, volume, muted);
}
