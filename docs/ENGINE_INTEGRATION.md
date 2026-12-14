# K-Dual Space: Engine Integration Notes (Phase 1)

Status: research notes written from general knowledge. Nothing below was verified against the live repositories, licenses or Android 15/16 behaviour. Verify each point before committing to an engine.

## Where the project stands

- Done in this drop: Flutter management UI, SQLite schema (spec section 11), environment records and per-environment storage folders, and a MethodChannel stub (`com.kainuwa.kdual/engine`) that reports "engine not installed".
- Not done: Kotlin bridge, engine integration, native libraries, app import, Google services. No environment can run an app yet.

## Why there is no `android/` folder in this drop

`kgit_build.yml` generates the Android host project only when `android/` does not exist, and then patches it (package name, app name, permissions, icon, signing, compileSdk 36). Adding a partial `android/` folder would stop that generation and break the build. The Kotlin bridge and engine have to be added in one step, together with a workflow decision (see below).

## Engine candidates to inspect

| Candidate | What to check |
|---|---|
| VirtualApp (open-source edition) | License terms (commercial use limits), last supported Android version, whether the open edition is maintained |
| BlackBox and its forks | Declared supported Android versions, license, Android 13 to 16 reports in issues, ARM64 libraries |
| Other forks (VirtualXposed family, etc.) | Same checks; many are abandoned |

Selection criteria: license allows your distribution, ARM64 native libs included, builds with current Gradle/AGP, actively fixed on Android 12+ (hidden API restrictions, foreground service rules, storage scoping), and an acceptable approach to multi-process app hosting.

## Known risks (important)

1. Android 15 and 16 are in the spec's testing targets, but open-source virtualization engines tend to lag new Android releases because they depend on hidden system APIs. Expect Android 11 to 13 to be the realistic first targets.
2. Google Play Store and Google Play Services inside a virtual environment are the hardest part of the spec. Play Services checks app signatures and device integrity, and sign-in or downloads often fail inside virtual spaces. Treat section 6 as a research goal, not a guaranteed feature. POC 001 correctly leaves it as secondary.
3. Target SDK: engines usually need a low targetSdk to keep working, which conflicts with newer Android restrictions and with Google Play publishing. The spec says direct APK distribution, which avoids the Play policy issue.
4. Package name: the repo uses `com.kainuwa.dualspace` (app_package.txt) but the spec's Kotlin path is `com/kainuwa/kdual/`. Kotlin packages do not have to match the application ID, but pick one deliberately. This drop uses the channel name `com.kainuwa.kdual/engine` only.

## Workflow decision needed before the Kotlin bridge

Options:
- A. Commit a full `android/` folder (generated once, then customized) so the workflow skips generation. You then own Gradle files and must keep compileSdk, signing and permissions correct yourself.
- B. Keep generation in CI and add a custom step in a separate workflow file (not `kgit_*.yml`) that copies engine sources from `engine/` into the generated `android/`. Your instructions say K-Git may replace `kgit_build.yml`, so custom steps must live in a different file.

Recommended next step: pick an engine candidate, inspect its repo (license, Android support, ARM64 libs), then decide A or B.

## Bridge contract (already used by the Flutter side)

- Channel: `com.kainuwa.kdual/engine`
- `getStatus` returns `{ "ready": bool, "message": String }`
- Planned next: `createEnvironment`, `installApk`, `launchApp`, `deleteEnvironment`, `listInstalledHostApps`
