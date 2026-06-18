# Pool Aim Overlay Starter - Clean V4

This is a clean iOS starter project for building an unsigned IPA in Codemagic.

It does not patch or bypass the old compiled IPA. It builds a new clean app with:

- Floating aim trainer menu
- Enable Lines
- Keep Line
- Manual Choose Pocket
- Pocket + / Pocket -
- Cue Ball Path
- Object Ball Path
- Cue After Hit
- Ghost Ball
- Landing Pointers
- Calibration Box
- Line Length slider
- Cue/Object bounce controls
- Demo pool table
- Geometry-based prediction solver

## Why this version is cleaner

This version does not include a handwritten `.xcodeproj/project.pbxproj` file. Codemagic generates a fresh Xcode project from `project.yml` using XcodeGen. This avoids the broken `project.pbxproj` parsing problem from the earlier build.

## Codemagic

Codemagic reads `codemagic.yaml`, installs XcodeGen if needed, generates the Xcode project, builds the app without signing, and creates this artifact:

`8BallPoolOverlay-unsigned.ipa`

Download the IPA from Codemagic artifacts and sign it on your phone.


V5 fix: removed iOS 15-only UIColor.systemCyan so the project can build with iOS 13 deployment target.
