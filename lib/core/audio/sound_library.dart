import 'package:focusflow/domain/entities/sound.dart';

/// Bundled sound catalog. Asset files are referenced by relative path
/// under `assets/sounds/...` declared in `pubspec.yaml`.
///
/// To keep the initial install size small, premium sounds use the same
/// asset folder convention but should be downloaded on demand in a
/// production deployment (this MVP ships them bundled).
abstract final class SoundLibrary {
  static const List<Sound> free = <Sound>[
    Sound(
      id: 'rain',
      name: 'Gentle Rain',
      assetPath: 'assets/sounds/free/rain.ogg',
      category: SoundCategory.nature,
      isPremium: false,
      tags: <String>['focus', 'sleep'],
    ),
    Sound(
      id: 'forest',
      name: 'Forest Birds',
      assetPath: 'assets/sounds/free/forest.ogg',
      category: SoundCategory.nature,
      isPremium: false,
      tags: <String>['break', 'relax'],
    ),
    Sound(
      id: 'ocean',
      name: 'Ocean Waves',
      assetPath: 'assets/sounds/free/ocean.ogg',
      category: SoundCategory.nature,
      isPremium: false,
      tags: <String>['sleep', 'relax'],
    ),
    Sound(
      id: 'cafe',
      name: 'Coffee Shop',
      assetPath: 'assets/sounds/free/cafe.ogg',
      category: SoundCategory.urban,
      isPremium: false,
      tags: <String>['focus', 'work'],
    ),
    Sound(
      id: 'white_noise',
      name: 'White Noise',
      assetPath: 'assets/sounds/free/white_noise.ogg',
      category: SoundCategory.abstract,
      isPremium: false,
      tags: <String>['focus', 'sleep'],
    ),
  ];

  static const List<Sound> premium = <Sound>[
    Sound(
      id: 'fireplace',
      name: 'Crackling Fireplace',
      assetPath: 'assets/sounds/premium/fireplace.ogg',
      category: SoundCategory.nature,
      isPremium: true,
      tags: <String>['relax', 'cozy'],
    ),
    Sound(
      id: 'thunder',
      name: 'Distant Thunderstorm',
      assetPath: 'assets/sounds/premium/thunder.ogg',
      category: SoundCategory.nature,
      isPremium: true,
      tags: <String>['focus', 'sleep'],
    ),
    Sound(
      id: 'library',
      name: 'Quiet Library',
      assetPath: 'assets/sounds/premium/library.ogg',
      category: SoundCategory.urban,
      isPremium: true,
      tags: <String>['focus', 'study'],
    ),
    Sound(
      id: 'train',
      name: 'Train Ride',
      assetPath: 'assets/sounds/premium/train.ogg',
      category: SoundCategory.urban,
      isPremium: true,
      tags: <String>['focus', 'travel'],
    ),
    Sound(
      id: 'binaural_focus',
      name: 'Binaural Focus Beats',
      assetPath: 'assets/sounds/premium/binaural_focus.ogg',
      category: SoundCategory.focus,
      isPremium: true,
      tags: <String>['focus', 'deep_work'],
    ),
  ];

  static List<Sound> all() => <Sound>[...free, ...premium];

  static Sound? byId(String id) {
    for (final Sound s in all()) {
      if (s.id == id) return s;
    }
    return null;
  }
}
