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

# FFmpeg Kit
-keep class com.arthenica.ffmpegkit.flutter.** { *; }
-keep class com.arthenica.ffmpegkit.** { *; }

# Just Audio & Others
-keep class com.ryanheise.just_audio.** { *; }
-keep class com.ryanheise.audio_session.** { *; }
-keep class com.baseflow.permissionhandler.** { *; }

-dontwarn dev.flutter.plugins.**
-dontwarn com.google.android.play.core.**
-ignorewarnings
