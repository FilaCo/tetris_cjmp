#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../.."
event=$1
target=$2
format=static

case "$target" in
    aarch64-linux-android24)
        platform=android
        format=dynamic
        ffi=java
        options='target/java/java-ffi.o --output-javagen-dir=${TETRIS_JAVA_INTEROP_OUTPUT_DIR}'
        ;;
    aarch64-apple-ios|aarch64-apple-ios-simulator)
        platform=ios
        ffi=objc
        options='--objc-interop-output-dir=${TETRIS_OBJC_INTEROP_OUTPUT_DIR}'
        # iOS bundles std bitcode. Android loads shared libraries.
        for package in core collection convert time random math binary io sync; do
            options+=" target/objc/libstd.$package.bc"
        done
        ;;
    '')
        platform=host
        # With full LTO, static Linux products are bitcode that GNU ld cannot link.
        if [[ $(uname -s) == Linux ]]; then
            format=dynamic
        fi
        ;;
    *) echo "Unsupported target $target" >&2; exit 1 ;;
esac

case "$event" in
    pre-build|pre-test|pre-bench)
        sed "s/@FORMAT@/$format/g" tetris/cjpm.toml.in > tetris/cjpm.toml
        if [[ $platform == host ]]; then
            os=$(uname -s | tr '[:upper:]' '[:lower:]')
            sed "s/@OS@/$os/g" tetris/host.toml.in >> tetris/cjpm.toml
            # CJPM discovers tests only in the selected product.
            host=tetris/target/host
            mkdir -p "$host"/{game,ui}
            find "$host" -type f -name '*.cj' -delete
            for pkg in game ui; do
                printf "features {os.%s}\npackage tetris.%s\n" "$os" "$pkg" > "$host/$pkg/$pkg.cj"
            done
            shopt -s nullglob
            for file in tetris/src/host/*.cj tetris/src/common/{,game/,ui/}*_test.cj; do
                path=${file#tetris/src/*/}
                sed -e '/^@NonProduct$/d' -e "s/^features {}/features {os.$os}/" "$file" > "$host/$path"
            done
        else
            sed -e "s/@FORMAT@/$format/g" -e "s/@TARGET@/$target/g" \
                -e "s/@FFI@/$ffi/g" -e "s|@OPTIONS@|$options|g" \
                tetris/mobile.toml.in >> tetris/cjpm.toml
            exec bash "tetris/scripts/$platform-bindings.sh" "$target"
        fi
        ;;
    post-build)
        if [[ $platform == ios ]]; then
            exec bash tetris/scripts/ios-bundle.sh "$target"
        fi
        ;;
esac
