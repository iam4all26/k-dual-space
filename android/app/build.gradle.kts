plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.kainuwa.dualspace"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    defaultConfig {
        applicationId = "com.kainuwa.dualspace"
        minSdk = flutter.minSdkVersion
        // The virtualization engine recommends targetSdk 28 or lower for compatibility.
        // This app is distributed as a direct APK, not through Google Play.
        targetSdk = 28
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    packaging {
        jniLibs {
            // The engine loads its native libraries from extracted files.
            useLegacyPackaging = true
        }
    }

    lint {
        // targetSdk 28 is deliberate (engine requirement, direct APK distribution),
        // so the Google Play target-API check must not stop release builds.
        disable += "ExpiredTargetSdkVersion"
        checkReleaseBuilds = false
        abortOnError = false
    }

    buildTypes {
        release {
            // Replaced by K-Git Studio's release signing step when the signing secrets are set.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_21
    }
}

dependencies {
    implementation(project(":Bcore"))
}

flutter {
    source = "../.."
}
