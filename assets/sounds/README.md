# Sound Assets

Placeholders are committed here so the `pubspec.yaml` asset declarations
resolve at build time. **They are not actual audio** — they are tiny
text files with an `.ogg` extension. Trying to play one will fail
gracefully via the audio engine's error handler.

## Replacing the placeholders

For production, replace each placeholder with a real OGG Vorbis file
that is:

1. **Royalty-free and license-cleared** for commercial use. The
   blueprint suggests sources like Epidemic Sound, AudioJungle, or
   self-recorded loops. **Never** include a file you cannot prove you
   have a perpetual commercial license for — Play Store will pull the
   app over a single DMCA strike.
2. **Looping cleanly**: encode with `-loop` markers (or render so the
   first and last samples match) to avoid the "click" the audio engine
   would otherwise pass through to the speaker.
3. **Reasonably sized**: target ≈ 500 KB for a 2-minute loop at
   `--bitrate 64`. Stay well under 1 MB per loop to keep install size
   small (Google Play has a soft cap of 150 MB per APK).
4. **Mono unless you specifically need stereo**: most ambient sounds
   collapse to mono with no perceptible quality loss and ~half the
   bandwidth.

## Asset IDs

The file names must match the `assetPath` values in
`lib/core/audio/sound_library.dart` exactly. Adding a new sound is a
matter of:

1. Dropping the OGG into the right folder (`free/` or `premium/`).
2. Adding a `Sound(...)` entry to `SoundLibrary`.
3. Updating the README for ASO if the sound has marketable terms in
   its name (e.g. "Japanese garden").
