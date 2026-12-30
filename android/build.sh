#!/bin/sh
# Builds dreadkeep.apk beside index.html, on Ubuntu or Debian with:
#   apt-get install aapt apksigner zipalign dalvik-exchange libandroid-23-java openjdk-17-jdk-headless
# KEYSTORE (password in KEYPASS) must stay the same for phones to accept an update. Never commit it.
set -e
cd "$(dirname "$0")"
JAR=/usr/lib/android-sdk/platforms/android-23/android.jar
: "${KEYSTORE:?set KEYSTORE to your key file}" "${KEYPASS:?set KEYPASS}"
rm -rf build && mkdir -p build/classes build/assets
cp ../index.html ../icon-192.png ../apple-touch-icon.png build/assets/
javac -nowarn -source 8 -target 8 -bootclasspath "$JAR" -d build/classes src/game/dreadkeep/*.java
dalvik-exchange --dex --min-sdk-version=24 --output=build/classes.dex build/classes
aapt package -f -M AndroidManifest.xml -S res -A build/assets -I "$JAR" -F build/raw.apk
(cd build && aapt add raw.apk classes.dex >/dev/null)
zipalign -f 4 build/raw.apk build/aligned.apk
export KEYPASS
apksigner sign --ks "$KEYSTORE" --ks-pass env:KEYPASS --out ../dreadkeep.apk build/aligned.apk
rm -rf build ../dreadkeep.apk.idsig
