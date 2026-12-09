#!/usr/bin/env bash

# This script is designed to be sourced, e.g. `source utils.sh`

WORKSPACE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CANGJIE_HOME=${CANGJIE_HOME:?set CANGJIE_HOME to the mobile SDK}

# cjpm doesn't tell a build script the profile.
BUILD_PROFILES=(debug release)

die() {
    printf '%s\n' "$*" >&2
    exit 1
}

cjslice_for() {
    local target_triple="$1"
    case "$target_triple" in
    *ios-simulator) echo "ios_simulator_aarch64_cjnative" ;;
    *ios) echo "ios_aarch64_cjnative" ;;
    *android*) echo "linux_android_aarch64_cjnative" ;;
    *) return 1 ;;
    esac
}

cjlibs_for() {
    local target_triple="$1"
    echo "$CANGJIE_HOME/lib/$(cjslice_for "$target_triple")"
}

cjmods_for() {
    local target_triple="$1"
    echo "$CANGJIE_HOME/modules/$(cjslice_for "$target_triple")"
}

# Apple

IOS_MIN_VERSION="${TETRIS_IOS_MIN_VERSION:?set TETRIS_IOS_MIN_VERSION to the iOS min version}"

sdk_for() {
    case "$1" in
        *-ios)       echo iphoneos ;;
        *-simulator) echo iphonesimulator ;;
        *)           return 1 ;;
    esac
}

clang_target_triple_for() {
    case "$1" in
        aarch64-apple-ios)           echo "arm64-apple-ios$IOS_MIN_VERSION" ;;
        aarch64-apple-ios-simulator) echo "arm64-apple-ios$IOS_MIN_VERSION-simulator" ;;
        *)                           return 1 ;;
    esac
}

ld_platform_for() {
    case "$1" in
        aarch64-apple-ios)           echo ios ;;
        aarch64-apple-ios-simulator) echo ios-simulator ;;
        *)                           return 1 ;;
    esac
}
