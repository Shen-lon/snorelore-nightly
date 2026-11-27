# SnoreLore Nightly

Personal Android build based on [davenicoll/snorelore](https://github.com/davenicoll/snorelore),
with fixes for overnight recording, background service lifecycle, and clip storage.
The original project's history and authorship are preserved in this repository.

**[Download the ARM64 APK](https://github.com/Shen-lon/snorelore-nightly/releases/download/v0.16.1-nightly.1/SnoreLore-Nightly-0.16.1-arm64.apk)**
 · [Release notes and checksum](https://github.com/Shen-lon/snorelore-nightly/releases/tag/v0.16.1-nightly.1)

This experimental build installs as **SnoreLore Nightly**, alongside the original
app. It records and replays sleep sounds; it does not transcribe speech. Static
analysis, 35 Dart tests, and 3 Android service tests passed. It has not yet been
tested overnight on an HONOR Magic V5.

Flutter app that records sleep noises overnight — snores, coughs, sleep-talking, alarms, pets — and lets you share the weird ones for laughs in the morning.

## What it does

- **Listen while you sleep.** Open the app and tap Start, then lock the screen and put the phone on your nightstand. Scheduled reminders need a tap when the app is in the background.
- **Only captures when something happens.** Waits out an ignore window (default 20 min) so falling asleep isn't recorded, then listens for sound crossing a sensitivity threshold.
- **Clips, not continuous.** Each captured segment runs until the configured silence period or maximum clip length is reached.
- **Categorised on-device.** An embedded [YAMNet](https://www.tensorflow.org/hub/tutorials/yamnet) TFLite model tags each clip (snoring, cough, sleep-talk, alarm, pet, doorbell, …). Nothing leaves your phone.
- **Playback with scrubbable waveform.** Drag through a clip, share it, or delete it — individually or a whole night at once.

## Settings

- Nightly bedtime reminders and automatic stop
- Ignore-first-N-minutes (0–60, default 20)
- Sensitivity (quiet-to-loud trigger threshold)
- Max clip length

## Getting started

```bash
flutter pub get
flutter run
```

Grant microphone and notification permissions on first launch.

## Overnight recording on Android

This version retains the Flutter recording engine when the activity closes,
waits for the microphone foreground service to be ready before opening the mic,
and keeps the CPU awake without keeping the display lit. A killed process is
not silently resurrected with a misleading "listening" notification.

On HONOR/MagicOS, search system Settings for **App launch**, choose SnoreLore
(or SnoreLore Nightly), disable **Manage automatically**, and enable **Run in
background**. Lock the app in Recent apps and disable Power saving for an
overnight session. In SnoreLore's Settings > Background, request the Android
battery optimization exemption as well. Menu labels vary between MagicOS builds;
the app cannot read or change HONOR's private App launch switches.

Android's battery exemption does not guarantee protection from manufacturer
cleanup. Force stop, reboot, powering off, microphone permission revocation,
and process termination can still end recording. Relaunch the app to inspect
the previous session and explicitly start again. These edits have not been
validated overnight on an HONOR Magic V5 / MagicOS 11 / Android 17 device.

An exact alarm does not grant permission to launch a background microphone.
This branch posts a bedtime reminder instead. Tapping it opens the app and
starts recording only if the original recording window has not expired.
Scheduled reminders are rearmed when they fire; after a reboot, reopen the app
to arm them again. Notification permission is needed to see reminders.

References: [HONOR background app settings](https://www.honor.com/uk/support/content/en-us00428704/),
[Android microphone service restrictions](https://developer.android.com/develop/background-work/services/fgs/restrictions-bg-start),
[Android 17 audio lifecycle requirements](https://developer.android.com/about/versions/17/changes/bg-audio).

## Personal test APK

Use Flutter 3.38.5 (Dart 3.10.4), JDK 17 and the Android SDK. The opt-in
`nightlyBuild` Gradle property changes the package to
`com.davenicoll.snorelore.nightly` and label to **SnoreLore Nightly**, so the
test APK can coexist with the upstream app. It has separate settings and clips.
The project uses the local debug signing key even for release builds.

```powershell
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release --target-platform android-arm64 --build-name 0.16.1-local --build-number 39 -PnightlyBuild=true
cd android
.\gradlew.bat :app:testReleaseUnitTest -PnightlyBuild=true -Ptarget-platform=android-arm64
```

The APK is in `build/app/outputs/flutter-apk/app-release.apk`. Keep the same
signing key for future updates. The new branch also serializes recording start/
stop, inference, and index updates; writes indexes via a flushed temporary file;
and always releases the service when saving the final clip fails. The TFLite
plugin is updated to 0.12.1, which uses LiteRT binaries with 16 KB page support.
No speech-to-text feature has been added.

Before relying on a whole night, test with Ignore first minutes set to 0:

1. Start in the app, speak, lock the screen for 10 minutes, then speak again.
2. Reopen it and confirm both clips play; repeat after closing the activity.
3. Stop and confirm the listening notification disappears.
4. Set a nearby bedtime reminder, background the app, and tap the reminder.
5. Confirm a missed reminder opened after its stop time does not start recording.
6. Then test overnight with your normal battery settings and inspect the session
   diagnostics in the morning. Disable the other recorder app during these tests.

## Build

```bash
flutter build apk --release
# → build/app/outputs/apk/release/snorelore.apk
```

## Release

Releases are created manually:

```bash
flutter build apk --release
gh release create vX.Y.Z \
  --title "vX.Y.Z" \
  --notes "Release notes" \
  build/app/outputs/apk/release/snorelore.apk
```

## Dependencies

- `record` — amplitude-triggered audio capture
- `just_audio` — playback with scrubbable position
- `tflite_flutter` + bundled YAMNet model — on-device classification
- `share_plus` — export clips
- `permission_handler`, `wakelock_plus`, `shared_preferences`, `path_provider`

## Privacy

All recording, classification, and storage happen on-device. Nothing is uploaded. When you share a clip, it uses the standard Android share sheet — the destination is entirely up to you.
