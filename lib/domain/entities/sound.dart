import 'package:meta/meta.dart';

/// Categories used by the sound library to group items.
enum SoundCategory { nature, urban, abstract, musical, focus }

/// Single ambient sound loop entry.
///
/// [assetPath] is the bundled path under `assets/sounds/...` for free
/// sounds; premium sounds may be lazily downloaded (handled by repository).
@immutable
class Sound {
  const Sound({
    required this.id,
    required this.name,
    required this.assetPath,
    required this.category,
    required this.isPremium,
    this.tags = const <String>[],
  });

  final String id;
  final String name;
  final String assetPath;
  final SoundCategory category;
  final bool isPremium;
  final List<String> tags;

  @override
  bool operator ==(Object other) =>
      other is Sound && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
