#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
IOS_SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
MAC_SDK="$(xcrun --sdk macosx --show-sdk-path)"
TMP_DIR="$(mktemp -d /tmp/wwdc2023-tests.XXXXXX)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/modcache-ios" "$TMP_DIR/modcache-mac"

echo "==> Typechecking full iOS app target (arm64-apple-ios15.2-simulator)..."
swiftc \
    -sdk "$IOS_SDK" \
    -target arm64-apple-ios15.2-simulator \
    -module-cache-path "$TMP_DIR/modcache-ios" \
    -Xfrontend -disable-sandbox \
    -parse-as-library \
    -typecheck \
    "$ROOT_DIR"/MyApp.swift \
    "$ROOT_DIR"/Theme/*.swift \
    "$ROOT_DIR"/Models/*.swift \
    "$ROOT_DIR"/Components/*.swift \
    "$ROOT_DIR"/Screens/*/*.swift
echo "iOS app typecheck succeeded."

echo "==> Compiling and running unit tests..."
swiftc \
    -sdk "$MAC_SDK" \
    -module-cache-path "$TMP_DIR/modcache-mac" \
    -Xfrontend -disable-sandbox \
    -parse-as-library \
    -o "$TMP_DIR/AppTests" \
    "$ROOT_DIR"/Theme/*.swift \
    "$ROOT_DIR"/Models/*.swift \
    "$ROOT_DIR"/Screens/Home/HomeViewModel.swift \
    "$ROOT_DIR"/Screens/ValueBet/ValueBetViewModel.swift \
    "$ROOT_DIR"/Screens/Challenge/ChallengeViewModel.swift \
    "$ROOT_DIR"/Screens/Roulette/RouletteViewModel.swift \
    "$ROOT_DIR"/Tests/AppTests.swift

"$TMP_DIR/AppTests"
