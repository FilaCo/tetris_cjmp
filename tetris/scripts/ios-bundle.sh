#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/utils.sh"
TARGET_TRIPLE=${1:?expected a mobile target triple}

releaseDir="$WORKSPACE_ROOT/target/$TARGET_TRIPLE/release"
cjArtifact="$releaseDir/tetris/src/ios/product/libtetris.a"
bundledArtifact="${TETRIS_CJ_ARTIFACT:?expected an archive path}"
mkdir -p "$(dirname "$bundledArtifact")"

cjLibs="$(cjlibs_for "$TARGET_TRIPLE")"
sdk="$(sdk_for "$TARGET_TRIPLE")"
ldPlatform="$(ld_platform_for "$TARGET_TRIPLE")"

build_registration_object() {
    local output
    output="$1"
    local sdkRoot sdkVersion

    sdkRoot=$(xcrun --sdk "$sdk" --show-sdk-path)
    sdkVersion=$(xcrun --sdk "$sdk" --show-sdk-version)

    xcrun --sdk "$sdk" ld -r -arch arm64 \
        -platform_version "$ldPlatform" "${TETRIS_IOS_MIN_VERSION:?expected the iOS min version}" "$sdkVersion" \
        -syslibroot "$sdkRoot" \
        "$cjLibs/section.o" \
        "$cjLibs/cjstart.o" \
        -o "$output"
}

build_bundled_artifact() {
    local registrationObject
    registrationObject="$1"
    local output
    output="$2"

    local runtime=(
        "$cjLibs/libcangjie-runtime.a"
        "$cjLibs/libcangjie-thread.a"
        "$cjLibs/libcangjie-aio.a"
        "$cjLibs/libboundscheck-static.a"
    )

    local ffi=(
        "$cjLibs/libobjc.internalFFI.a"
        "$cjLibs/libcangjie-std-coreFFI.a"
        "$cjLibs/libcangjie-std-randomFFI.a"
        "$cjLibs/libcangjie-std-timeFFI.a"
    )

    xcrun --sdk "$sdk" libtool -static -arch_only arm64 \
        -o "$output" \
        "$cjArtifact" \
        "$registrationObject" \
        "${runtime[@]}" \
        "${ffi[@]}"
}

workDir="$(mktemp -d "$releaseDir/.bundle.XXXXXX")"
trap 'rm -rf "$workDir"' EXIT

build_registration_object "$workDir/cj-image.o"
build_bundled_artifact "$workDir/cj-image.o" "$workDir/libtetris_bundled.a"
mv -f "$workDir/libtetris_bundled.a" "$bundledArtifact"
