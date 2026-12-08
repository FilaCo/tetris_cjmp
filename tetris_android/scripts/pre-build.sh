#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/utils.sh"
TARGET_TRIPLE=${1:?expected a mobile target triple}

copy_interop_libs() {
    local dest="$WORKSPACE_ROOT/tetris_android/target/java"
    local cjMods="$(cjmods_for "$TARGET_TRIPLE")"
    local cjLibs="$(cjlibs_for "$TARGET_TRIPLE")"
    mkdir -p "$dest"
    cp "$cjMods"/java.* "$dest/"
    cp "$cjLibs"/libjava.internalFFI.a "$dest/"
}

generate_mirrors() (
    local android_jar="${ANDROID_HOME:?set ANDROID_HOME to the Android SDK}/platforms/android-37.0/android.jar"
    if [[ ! -f "$android_jar" ]]; then
        echo "Missing Android platform jar: $android_jar" >&2
        return 1
    fi

    local dest="$WORKSPACE_ROOT/tetris_android/src/mirrors"
    local staging
    local -a mirror_classes=(android.view.View)

    mkdir -p "$WORKSPACE_ROOT/target"
    staging=$(mktemp -d "$WORKSPACE_ROOT/target/android-mirrors.XXXXXX")
    trap 'rm -rf "$staging"' EXIT

    java -Dpackage.mode=true -Dpackage.name=tetris_android.mirrors -Dgen.closure.depth=0 \
        -jar "$CANGJIE_HOME/tools/bin/java-mirror-gen.jar" \
        --boot-class-path "$android_jar" --class-path "$android_jar" \
        -d "$staging" "${mirror_classes[@]}"

    mkdir -p "$dest"
    cp "$staging/tetris_android/mirrors/src/"*.cj "$dest/"
)

copy_interop_libs
generate_mirrors
