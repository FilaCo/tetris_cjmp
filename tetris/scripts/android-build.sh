#!/usr/bin/env bash
set -euo pipefail

# CJPM compiles the workspace hook for the host before cross-compiling the game.
if [[ $(uname -s) == Darwin ]]; then
    SDKROOT=$(xcrun --sdk macosx --show-sdk-path)
    export SDKROOT
fi
exec "$CANGJIE_HOME/tools/bin/cjpm" "$@"
