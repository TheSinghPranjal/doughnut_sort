import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: credentials live in android/key.properties (git-ignored) and
// are never hardcoded. storeFile is resolved relative to the android/ folder.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        keystorePropertiesFile.inputStream().use { load(it) }
    }
}

android {
    namespace = "com.the_lazy_bear_club.doughnut_sort"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.the_lazy_bear_club.doughnut_sort"
        // Versions come from pubspec.yaml (version: name+code).
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = keystoreProperties.getProperty("storeFile")?.let { rootProject.file(it) }
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            // R8: shrink, optimize and obfuscate Java/Kotlin code; strip unused resources.
            isMinifyEnabled = true
            isShrinkResources = true
            isDebuggable = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

// Fail release builds loudly instead of silently producing a debug-signed or
// unsigned bundle. Debug/profile builds are unaffected.
gradle.taskGraph.whenReady {
    val releaseTask = allTasks.any { it.project == project && it.name.endsWith("Release") &&
        (it.name.startsWith("bundle") || it.name.startsWith("assemble")) }
    if (releaseTask && !keystorePropertiesFile.exists()) {
        throw GradleException(
            "Release signing requires android/key.properties (upload key). " +
                "Refusing to fall back to the debug key.",
        )
    }
}

flutter {
    source = "../.."
}
