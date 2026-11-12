# NfcScreenOff

[![Build](https://github.com/salihburock/NfcScreenOff/actions/workflows/build.yml/badge.svg)](https://github.com/salihburock/NfcScreenOff/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Xposed module that brings back screen-off card emulation for
[Card Emulator Pro](https://play.google.com/store/apps/details?id=com.yuanwofei.cardemulator.pro) on Android 17.

> **Not maintained.** Made for my own phone and shared as-is in case someone has a
> similar setup. On the device below the hook is verified (with the screen off the NFC stack stays
> in `ON_UNLOCKED`), but card emulation itself hasn't been tried against a reader yet.
> Likely works on other AOSP-based Android 17 ROMs; not needed on Android 16 and older, where Card Emulator's own hook still works.

## Requirements

- Android 17
- LSPosed / Vector (Xposed API 93+)
- Card Emulator Pro with "work with screen off" enabled

## Install

1. Install the APK from Releases (or build it, see below).
2. Enable it in the LSPosed/Vector manager. Scope: `com.android.nfc` (pre-selected).
3. Reboot.

## How it works

Card Emulator Pro's own hook looks up `NfcService.MSG_APPLY_SCREEN_STATE` and the
`ScreenStateHelper` constants by name. On Android 17 those got inlined, so its hook
fails and the NFC controller stops listening when the screen turns off.

This module hooks `NfcService.sendMessage(int, Object)` and
`NfcService$ApplyRoutingTask.doInBackground(Integer[])` with the values hard-coded:
any screen state below `ON_LOCKED` is reported as `ON_UNLOCKED`. It follows Card
Emulator's own toggle file, `/data/nfc/enable_nfc_screen_off`, so the switch in the
app still works.

## Tested on

Hook only (see above): Poco X3 NFC, Project Infinity-X 4.2 (Android 17), Vector 2.2

## Build

Plain SDK tools, no Gradle. Needs JDK 11+ and an Android SDK with build-tools and a
platform installed (`$ANDROID_HOME`, default `~/Android/Sdk`).

    ./build.sh

## License

[MIT](LICENSE)
