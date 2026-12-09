#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/utils.sh"
TARGET_TRIPLE=${1:?expected a mobile target triple}
PROJECT_ROOT="$WORKSPACE_ROOT/tetris_android"

copy_interop_libs() {
    local dest
    dest="$PROJECT_ROOT/target/java"
    local cjMods
    cjMods="$(cjmods_for "$TARGET_TRIPLE")"
    local cjLibs
    cjLibs="$(cjlibs_for "$TARGET_TRIPLE")"

    mkdir -p "$dest"

    cp "$cjMods"/java.* "$dest/"
    cp "$cjLibs"/libjava.internalFFI.a "$dest/"
}

generate_bindings() (
    local android_jar
    android_jar="${ANDROID_HOME:?set ANDROID_HOME to the Android SDK}/platforms/android-37.0/android.jar"
    if [[ ! -f "$android_jar" ]]; then
        die "Missing Android platform jar: $android_jar"
        return 1
    fi

    local dest
    dest="$PROJECT_ROOT/src/bindings"
    local staging
    local -a binding_classes
    binding_classes=(android.view.View)

    mkdir -p "$PROJECT_ROOT/target"
    staging=$(mktemp -d "$PROJECT_ROOT/target/android-bindings.XXXXXX")
    trap 'rm -rf "$staging"' EXIT

    java -Dpackage.mode=true -Dpackage.name=tetris_android.bindings -Dgen.closure.depth=0 \
        -jar "$CANGJIE_HOME/tools/bin/java-mirror-gen.jar" \
        --boot-class-path "$android_jar" --class-path "$android_jar" \
        -d "$staging" "${binding_classes[@]}"

    mkdir -p "$dest"
    cp "$staging/tetris_android/bindings/src/"*.cj "$dest/"
)

copy_interop_libs
generate_bindings
