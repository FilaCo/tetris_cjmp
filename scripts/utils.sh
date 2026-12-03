#!/usr/bin/env bash

# This script is designed to be sourced, e.g. `source utils.sh`

WORKSPACE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# cjpm doesn't tell a build script the profile.
BUILD_PROFILES=(debug release)

target_interop_lang_for() {
    case "$1" in
    aarch64-linux-android24) echo "java" ;;
    aarch64-apple-ios | aarch64-apple-ios-simulator) echo "objc" ;;
    *)
        printf 'Unsupported mobile target: %s\n' "$1" >&2
        return 1
        ;;
    esac
}

sdk_for() {
    case "$1" in
    aarch64-apple-ios) echo "iphoneos" ;;
    aarch64-apple-ios-simulator) echo "iphonesimulator" ;;
    *) return 1 ;;
    esac
}

# $1 - target triple
cangjie_slice_for() {
    case "$1" in
    aarch64-apple-ios-simulator) echo "ios_simulator_aarch64_cjnative" ;;
    aarch64-apple-ios) echo "ios_aarch64_cjnative" ;;
    aarch64-linux-android24) echo "linux_android_aarch64_cjnative" ;;
    *) return 1 ;;
    esac
}

# $1 - target triple
cangjie_lib_dir_for() {
    echo "$CANGJIE_HOME/lib/$(cangjie_slice_for "$1")"
}

package_output_dir_for() {
    echo "$WORKSPACE_ROOT/target/$1/$2"
}
