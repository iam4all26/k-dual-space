# K-Dual Space: Engine Integration

Engine: NewBlackbox (https://github.com/ALEX5402/NewBlackbox, Apache 2.0), vendored in `engine/vendor/newblackbox/`.
See `engine/vendor/newblackbox/NOTICE-KDUAL.md` for the changes made to the vendored copy.

## Status

- Integrated, not yet verified: nothing here has been compiled or run. The first CI build and a real phone test decide whether it works.
- POC 001 flow wired in the UI: create environment, import an installed app or an APK into it, launch it, delete the environment.
- Google services: the engine exposes an install-from-host feature. It is wired to Environment details > Google Services. Whether sign-in and Play Store work is unknown until tested.

## How it is wired

- `android/` is committed (so `kgit_build.yml` does not regenerate it). It is based on Flutter 3.50 stable's template: AGP 9.3.1, Gradle 9.5.0.
- `android/settings.gradle.kts` includes the vendored modules `:Bcore`, `:black-reflection`, `:compiler` from `engine/vendor/newblackbox/`.
- `android/app/build.gradle.kts`: `targetSdk = 28` (engine recommendation), Java 21, legacy JNI packaging, `implementation(project(":Bcore"))`.
- `android/gradle.properties`: `shrink=false`. Code shrinking must stay off because the engine uses reflection.
- Kotlin: `KDualApplication` initializes the engine, `EngineBridge` serves the Flutter MethodChannel `com.kainuwa.kdual/engine`, `MainActivity` handles the APK picker.
- Engine user IDs: `env_001` is user 0, `env_002` is user 1, and so on.

## Known risks

- Android 15 and 16 are unverified. Expect problems on the newest Android versions.
- ARM64 and ARMv7 only (the engine ships no x86 libraries). Build with `apk_abi = arm64-v8a` for a smaller file.
- `targetSdk 28` means the APK is for direct install, not Google Play.
- Apps with anti-virtualization checks, Play Integrity or DRM may refuse to run.
- NDK 29 is downloaded by Gradle for the engine's native code, so the first build is slower.
- The upstream engine could upload logs to a third-party server. That is disabled in the vendored copy. Do not re-enable it.
