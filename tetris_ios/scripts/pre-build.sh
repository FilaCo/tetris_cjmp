#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/utils.sh"
PROJECT_ROOT="$WORKSPACE_ROOT/tetris_ios"
TARGET_TRIPLE=${1:?expected a mobile target triple}

copy_interop_libs() {
    local dest
    dest="$PROJECT_ROOT/target/objc"
    local cjMods
    cjMods="$(cjmods_for "$TARGET_TRIPLE")"

    mkdir -p "$dest"

    cp "$cjMods"/objc.* "$dest/"
}

generate_bindings() {
    local outputPath
    outputPath="src/foundation"
    local objCInteropGenCfgPath
    objCInteropGenCfgPath="$PROJECT_ROOT/target/ObjCInteropGen.toml"
    local sdkName
    sdkName="$(sdk_for "$TARGET_TRIPLE")"
    local sdk
    sdk="$(xcrun --sdk "$sdkName" --show-sdk-path)"
    local resDir
    resDir="$(xcrun --sdk "$sdkName" clang -print-resource-dir)"

    sed -e "s|@SDK@|$sdk|g" -e "s|@RES_DIR@|$resDir|g" \
        -e "s|@CLANG_TRIPLE@|$(clang_target_triple_for "$TARGET_TRIPLE")|g" \
        -e "s|@OUTPUT_PATH@|$outputPath|g" \
        "$WORKSPACE_ROOT/ObjCInteropGen.toml.in" > "$objCInteropGenCfgPath"

    local rc
    rc=0
    ObjCInteropGen "$objCInteropGenCfgPath" 2>&1 | grep -vE "unsupported feature" || rc="${PIPESTATUS[0]}"
    return "$rc"
}

fix_bindings() {
    # ObjCInteropGen omits UIView's inherited initializer on UILabel.
    sed -i '' '/class UILabel <: /a\
    public init()
' src/foundation/UILabel.cj
    find "$PROJECT_ROOT/src/foundation" -type f -name '*.cj' -exec \
        sed -E -i '' 's/^([[:blank:]]*)foreign[[:blank:]]+func([[:blank:]]+)/\1@ObjCMirror public func\2/' {} +
}

copy_interop_libs
generate_bindings
fix_bindings
