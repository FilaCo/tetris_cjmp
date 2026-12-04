#!/usr/bin/env bash

# This script is designed to be sourced, e.g. `source utils.sh`

WORKSPACE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CANGJIE_HOME=${CANGJIE_HOME:?set CANGJIE_HOME to the mobile SDK}

# cjpm doesn't tell a build script the profile.
BUILD_PROFILES=(debug release)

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