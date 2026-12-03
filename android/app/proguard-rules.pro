# Project-specific R8 rules. Flutter and plugin consumer rules (audioplayers,
# shared_preferences) are applied automatically by their Gradle plugins.

# Strip verbose/debug/info android.util.Log calls from release code.
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
    public static int i(...);
}

# Keep line numbers for readable Play Console stack traces, hide source names.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
