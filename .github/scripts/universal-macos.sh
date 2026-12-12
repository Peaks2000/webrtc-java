#!/usr/bin/env bash
# Build both slices from the pinned source on a macOS Intel runner.
set -euo pipefail
test "$(uname -m)" = x86_64
test "$WEBRTC_PLATFORM" = macos-aarch64
arm=libwebrtc-java-macos-aarch64.dylib
intel=libwebrtc-java-macos-x86_64.dylib
libs=webrtc-jni/build/libs
mkdir -p mac/arm mac/intel mac/universal mac/test
cp "$libs/webrtc-java-1.0.4-macos-aarch64.jar" mac/native.jar
unzip -j mac/native.jar "$arm" -d mac/arm
lipo "mac/arm/$arm" -verify_arch arm64

# Keep separate CMake, WebRTC and JNI output directories for the Intel build.
x64="$WEBRTC_CHECKOUT_FOLDER-intel"
mkdir "$x64"
cp -R "$WEBRTC_CHECKOUT_FOLDER/depot_tools" "$x64/depot_tools"
WEBRTC_PLATFORM=macos-x86_64 WEBRTC_CHECKOUT_FOLDER="$x64" \
  gradle --no-daemon --no-build-cache --offline --console=plain :webrtc-jni:clean :webrtc-jni:jar
test "$(git -C "$x64/src" rev-parse HEAD)" = "$(git -C "$WEBRTC_CHECKOUT_FOLDER/src" rev-parse HEAD)"
unzip -j "$libs/webrtc-java-1.0.4-macos-x86_64.jar" "$intel" -d mac/intel
lipo "mac/intel/$intel" -verify_arch x86_64
lipo -create "mac/arm/$arm" "mac/intel/$intel" -output "mac/universal/$arm"
lipo "mac/universal/$arm" -verify_arch arm64 x86_64
codesign --verify --all-architectures "mac/universal/$arm" || codesign --force --sign - "mac/universal/$arm"
codesign --verify --all-architectures "mac/universal/$arm"
for arch in arm64 x86_64; do
  nm -arch "$arch" -gU "mac/universal/$arm" | awk '/_Java_|_JNI_OnLoad/{print $NF}' | sort >"mac/$arch.exports"
  test -s "mac/$arch.exports"
done
diff -u mac/arm64.exports mac/x86_64.exports
jar uf mac/native.jar -C mac/universal "$arm"
cp mac/native.jar "$libs/webrtc-java-1.0.4-macos-aarch64.jar"

# The upstream loader requests the host architecture's filename. Exercise the
# identical universal dylib under that name on the test classpath only.
cp "mac/universal/$arm" "mac/test/$intel"
jar cf mac/test.jar -C mac/test "$intel"
unzip -p mac/native.jar "$arm" | cmp - "mac/test/$intel"
