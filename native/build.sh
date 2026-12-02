#!/bin/bash
set -euo pipefail

out="$1"
mkdir -p "$out/simulator"
build_slice() {
    local sdk="$1" target="$2" archive="$3"
    xcrun --sdk "$sdk" swiftc native/NumericText.swift -parse-as-library -O \
        -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -target "$target" \
        -module-cache-path "$out/modules" -emit-library -static -o "$archive"
}

build_slice iphoneos arm64-apple-ios15.0 "$out/libNumericText.a"
for arch in arm64 x86_64; do
    build_slice iphonesimulator "$arch-apple-ios15.0-simulator" "$out/simulator/$arch.a"
done
xcrun lipo -create "$out/simulator/arm64.a" "$out/simulator/x86_64.a" -output "$out/simulator/libNumericText.a"
rm -rf "${out:?}/NumericText.xcframework"
xcodebuild -create-xcframework -library "$out/libNumericText.a" \
    -library "$out/simulator/libNumericText.a" -output "$out/NumericText.xcframework"
