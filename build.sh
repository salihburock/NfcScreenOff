#!/usr/bin/env bash
# Builds NfcScreenOff.apk with the plain SDK tools, no Gradle.
# Signs with $KEYSTORE / $KEYSTORE_PASS / $KEY_ALIAS if set, otherwise the debug key.
set -euo pipefail
cd "$(dirname "$0")"

NAME=NfcScreenOff
SDK=${ANDROID_HOME:-$HOME/Android/Sdk}
BT=$(ls -d "$SDK"/build-tools/* | sort -V | tail -1)
JAR=$(ls -d "$SDK"/platforms/android-* | sort -V | tail -1)/android.jar
OUT=build

# Xposed API, compile-only (provided by the framework at runtime)
API=$OUT/api-82.jar
API_SHA256=f48c635f1c7469fdec0e00ad2ea0b7a6b2f5b55065784a35b7ca3a84615e8e25
mkdir -p "$OUT"
[ -f "$API" ] || curl -sfL -o "$API" https://api.xposed.info/de/robv/android/xposed/api/82/api-82.jar
echo "$API_SHA256  $API" | sha256sum -c --quiet

rm -rf "$OUT"/{classes,dex,res} && mkdir -p "$OUT"/{classes,dex,res}
javac --release 11 -cp "$JAR:$API" -d "$OUT/classes" $(find src -name '*.java')
"$BT/d8" --release --min-api 33 --lib "$JAR" --classpath "$API" --output "$OUT/dex" $(find "$OUT/classes" -name '*.class')

"$BT/aapt2" compile --dir res -o "$OUT/res/res.zip"
"$BT/aapt2" link -I "$JAR" --manifest AndroidManifest.xml -A assets \
    -o "$OUT/unsigned.apk" "$OUT/res/res.zip"
(cd "$OUT/dex" && zip -q ../unsigned.apk classes.dex)
"$BT/zipalign" -f 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"

KS=${KEYSTORE:-$HOME/.android/debug.keystore}
if [ -z "${KEYSTORE:-}" ] && [ ! -f "$KS" ]; then
    mkdir -p "$(dirname "$KS")"
    keytool -genkeypair -keystore "$KS" -storepass android -alias androiddebugkey -keypass android \
        -keyalg RSA -validity 10000 -dname "CN=Android Debug,O=Android,C=US" >/dev/null
fi
"$BT/apksigner" sign --ks "$KS" --ks-pass "pass:${KEYSTORE_PASS:-android}" \
    ${KEY_ALIAS:+--ks-key-alias "$KEY_ALIAS"} --out "$NAME.apk" "$OUT/aligned.apk"
echo "built $(pwd)/$NAME.apk"
