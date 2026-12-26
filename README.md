# KITSUNE Spoofer

A native SwiftUI iOS location simulator project with a GitHub Actions workflow.

## What it does
- Displays the device's current location after permission is granted.
- Lets you enter latitude and longitude manually.
- Provides sample location presets.
- Simulates a selected coordinate **inside the KITSUNE app only**.
- Shows the selected coordinate on an Apple Map.
- Includes a GitHub Actions workflow that builds an unsigned IPA artifact.

## Important iOS limitation
A normal, non-jailbroken iOS app cannot replace the system location delivered to every other app. This project does not alter Snapchat or other third-party apps, bypass their protections, or inject a fake system-wide GPS signal. The simulator in this project is app-local. For authorized testing of your own app, use Xcode's GPX location simulation.

## Build with GitHub Actions
1. Create a GitHub repository and upload the contents of this ZIP to its root.
2. Ensure the workflow is at `.github/workflows/build-ipa.yml`.
3. Push to the `main` branch, or open **Actions → Build KITSUNE iOS App → Run workflow**.
4. Open the completed workflow run and download the `KITSUNE-Spoofer-iOS` artifact.
5. The artifact contains `KITSUNE-Spoofer-unsigned.ipa` and `build.log`.

The IPA is unsigned. Installing it on a physical iPhone requires signing with an Apple Developer provisioning profile/certificate or another legitimate signing method. The workflow does not create signing credentials.

## Project layout
```text
.github/workflows/build-ipa.yml
project.yml
Sources/
  KitsuneSpooferApp.swift
  ContentView.swift
  LocationSimulator.swift
  Assets.xcassets/
    AppIcon.appiconset/
```

## Local build
On a Mac with Xcode and XcodeGen installed:
```bash
brew install xcodegen
xcodegen generate
xcodebuild -project KitsuneSpoofer.xcodeproj \
  -scheme KitsuneSpoofer \
  -sdk iphoneos \
  -configuration Release \
  CODE_SIGNING_ALLOWED=NO build
```
