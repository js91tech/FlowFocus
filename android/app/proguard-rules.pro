# ============================================================
# ProGuard / R8 rules for FocusFlow.
# ============================================================
#
# Flutter, Riverpod, just_audio, hive and flutter_local_notifications
# all rely on reflection-style invocations from generated code; the
# rules below ensure R8 in `release` builds does not strip code paths
# that the runtime needs.

# Flutter base.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Just Audio uses media3 / ExoPlayer under the hood.
-keep class com.google.android.exoplayer2.** { *; }
-keep class androidx.media3.** { *; }

# Hive uses runtime type info for typed boxes.
-keep class hive.** { *; }
-keep class com.hivedb.** { *; }

# Local notifications calls JSON-serialisable model classes via reflection.
-keep class com.dexterous.** { *; }

# Keep annotations for tooling.
-keepattributes *Annotation*

# Drop debug logging entirely from the release binary to avoid leaking
# diagnostic info to logcat (a common Android security finding).
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}
