import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (ADR-067, docs/RELEASE.md). The upload key's details live
// in android/key.properties, which is never committed (.gitignore). Without
// it a release build is signed with the debug key so CI and local builds
// still work, but such a build cannot be uploaded to Google Play.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.chowdhuryelab.smart_kids_doodle"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Permanent once the first build is uploaded to Google Play.
        applicationId = "com.chowdhuryelab.smart_kids_doodle"
        // Flutter 3.50 defaults: minSdk 24, targetSdk 36 (meets Play's
        // target API requirement for new apps in 2026; see docs/RELEASE.md).
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                fun prop(name: String): String =
                    keystoreProperties.getProperty(name)
                        ?: throw GradleException("android/key.properties is missing '$name' (docs/RELEASE.md)")
                storeFile = file(prop("storeFile")) // relative to android/app, or absolute
                storePassword = prop("storePassword")
                keyAlias = prop("keyAlias")
                keyPassword = prop("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                // quiet, not warn: `flutter build` runs Gradle with -q, which hides warn.
                logger.quiet(
                    "WARNING: android/key.properties not found. The release build is signed " +
                        "with the DEBUG key and cannot be uploaded to Google Play. See docs/RELEASE.md.",
                )
                signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
