pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.1" apply false
    id("com.android.library") version "9.3.1" apply false
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}

include(":app")

// K-Dual Engine: vendored NewBlackbox modules (see engine/vendor/newblackbox/NOTICE-KDUAL.md)
include(":black-reflection")
include(":compiler")
include(":Bcore")
project(":black-reflection").projectDir = file("../engine/vendor/newblackbox/black-reflection")
project(":compiler").projectDir = file("../engine/vendor/newblackbox/compiler")
project(":Bcore").projectDir = file("../engine/vendor/newblackbox/Bcore")
