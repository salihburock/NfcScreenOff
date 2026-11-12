# NfcScreenOff

LSPosed/Xposed module that brings back screen-off card emulation for
[Card Emulator Pro](https://play.google.com/store/apps/details?id=com.yuanwofei.cardemulator.pro) on Android 17.

Card Emulator Pro's own hook looks up `NfcService.MSG_APPLY_SCREEN_STATE` and the
`ScreenStateHelper` constants by name. On Android 17 those got inlined, so the hook
fails and the NFC controller stops listening when the screen turns off. This module
does the same thing with the values hard-coded: any screen state below
`ON_LOCKED` is reported to the NFC stack as `ON_UNLOCKED`.

It follows Card Emulator's own toggle, `/data/nfc/enable_nfc_screen_off`, so the
switch in the app still works.

**Scope:** `com.android.nfc`

Tested on Project Infinity-X 4.2 (Android 17), Poco X3 NFC, Vector 2.2.

## Build

Plain SDK tools, no Gradle. Needs build-tools 36 and platform 36 under `~/Android/Sdk`.

    ./build.sh
