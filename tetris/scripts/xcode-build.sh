#!/usr/bin/env bash

set -euo pipefail

: "${CANGJIE_HOME:?set CANGJIE_HOME to the mobile SDK}"
: "${TETRIS_CJ_TARGET:?expected Xcode to select an iOS target}"
: "${TETRIS_OBJC_INTEROP_OUTPUT_DIR:?expected an ObjC output directory}"

export PATH="$CANGJIE_HOME/bin:$CANGJIE_HOME/tools/bin:$PATH"
export TETRIS_IOS_MIN_VERSION="${IPHONEOS_DEPLOYMENT_TARGET:?expected Xcode to set IPHONEOS_DEPLOYMENT_TARGET}"

cd "$(dirname "${BASH_SOURCE[0]}")/../.."
mkdir -p "$TETRIS_OBJC_INTEROP_OUTPUT_DIR"

macOsSdk="$(xcrun --sdk macosx --show-sdk-path)"
SDKROOT="$macOsSdk" exec cjpm build -m tetris --target "$TETRIS_CJ_TARGET"
