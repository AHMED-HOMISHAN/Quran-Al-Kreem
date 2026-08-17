# Release builds run R8 with shrinking and obfuscation on. These are the
# classes reached only by reflection or by the platform, which R8 cannot see
# and would otherwise strip.

# --- flutter_local_notifications -------------------------------------------
# The scheduled-notification and boot receivers are named in the manifest and
# instantiated by the OS, and the plugin deserialises its stored schedules with
# Gson, so the model classes must keep their field names.
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class * extends com.dexterous.flutterlocalnotifications.models.** { *; }

# --- Gson (pulled in by the notifications plugin) ---------------------------
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken

# Gson keeps generic signatures of serialised fields.
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}

# --- Play Core --------------------------------------------------------------
# Flutter's embedding references Play Core for deferred components. This app
# ships no deferred components, so the library is absent and R8 would fail on
# the dangling references.
-dontwarn com.google.android.play.core.**

# --- Flutter embedding ------------------------------------------------------
# Referenced from the generated plugin registrant and the manifest.
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }

# Entry points annotated for the Dart VM are invoked from native code.
-keepclasseswithmembers class * {
  @io.flutter.embedding.engine.plugins.FlutterPlugin <methods>;
}
