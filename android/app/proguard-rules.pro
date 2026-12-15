# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Flutter Native Plugins
-keep class dev.flutter.plugins.** { *; }
-keep class dev.flutter.pigeon.** { *; }
-keep class dev.flutter.plugins.pathprovider.** { *; }
-keep class dev.flutter.plugins.integration_test.** { *; }

# File Picker
-keep class com.mr.flutter.plugin.filepicker.** { *; }
-keep class miguelruivo.flutter.plugins.filepicker.** { *; }

# FFmpeg Kit (ffmpeg_kit_flutter_new uses com.antonkarpenko, NOT com.arthenica)
# ⚠️ DO NOT change these rules. The package name is com.antonkarpenko, not com.arthenica.
-keep class com.antonkarpenko.ffmpegkit.** { *; }
-keep class com.arthenica.ffmpegkit.** { *; }
-keep class com.arthenica.smartexception.** { *; }

# Just Audio & Others
-keep class com.ryanheise.just_audio.** { *; }
-keep class com.ryanheise.audio_session.** { *; }
-keep class com.baseflow.permissionhandler.** { *; }

# Audiotags
-keep class com.nickaknudson.audiotags.** { *; }
-keep class com.erikas.audiotags.** { *; }

-dontwarn dev.flutter.plugins.**
-dontwarn com.google.android.play.core.**
-dontwarn com.arthenica.**
-dontwarn com.antonkarpenko.**
-ignorewarnings
