#!/usr/bin/env bash
# Builds NfcScreenOff.apk (LSPosed module) with the plain SDK tools, no Gradle.
set -euo pipefail
cd "$(dirname "$0")"

BT=~/Android/Sdk/build-tools/36.0.0
JAR=~/Android/Sdk/platforms/android-36/android.jar
OUT=build
rm -rf "$OUT" && mkdir -p "$OUT"/{stubs,classes,dex,res}

javac --release 11 -d "$OUT/stubs" $(find stubs -name '*.java')
javac --release 11 -cp "$JAR:$OUT/stubs" -d "$OUT/classes" $(find src -name '*.java')
"$BT/d8" --release --min-api 33 --lib "$JAR" --output "$OUT/dex" $(find "$OUT/classes" -name '*.class')

"$BT/aapt2" compile --dir res -o "$OUT/res/res.zip"
"$BT/aapt2" link -I "$JAR" --manifest AndroidManifest.xml -A assets \
    -o "$OUT/unsigned.apk" "$OUT/res/res.zip"
(cd "$OUT/dex" && zip -q ../unsigned.apk classes.dex)

"$BT/zipalign" -f 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"
"$BT/apksigner" sign --ks ~/.android/debug.keystore --ks-pass pass:android \
    --out NfcScreenOff.apk "$OUT/aligned.apk"
echo "built $(pwd)/NfcScreenOff.apk"
