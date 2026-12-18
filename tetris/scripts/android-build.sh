#!/usr/bin/env bash
set -euo pipefail

# CJPM compiles the workspace hook for the host before cross-compiling the game.
if [[ $(uname -s) == Darwin ]]; then
    SDKROOT=$(xcrun --sdk macosx --show-sdk-path)
    export SDKROOT
elif [[ $(uname -s) == Linux ]]; then
    # Gradle can select the SDK without inheriting its host runtime paths.
    set +u
    source "$CANGJIE_HOME/envsetup.sh"
    set -u
fi
exec "$CANGJIE_HOME/tools/bin/cjpm" "$@"
