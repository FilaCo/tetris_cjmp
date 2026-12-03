#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/utils.sh"
target=${1:?expected a mobile target triple}

copy_interop_modules() {
    local package=$1 slice=$2
    local modules="${CANGJIE_HOME:?set CANGJIE_HOME to the mobile SDK}/modules/$slice"
    # cjpm resolves binary modules from a directory named after their root package.
    local dest="$WORKSPACE_ROOT/target/$target/interop/$package"
    mkdir -p "$dest"
    cp "$modules/$package".* "$dest/"
}

generate_android_mirrors() (
    local binding="$WORKSPACE_ROOT/tetris/src/android/binding"
    if compgen -G "$binding/*.cj" > /dev/null; then
        return
    fi

    local android_jar="${ANDROID_HOME:?set ANDROID_HOME to the Android SDK}/platforms/android-37.0/android.jar"
    if [[ ! -f "$android_jar" ]]; then
        echo "Missing Android platform jar: $android_jar" >&2
        return 1
    fi

    local staging
    staging=$(mktemp -d "$WORKSPACE_ROOT/target/$target/android-mirrors.XXXXXX")
    trap 'rm -rf "$staging"' EXIT
    local -a mirror_classes=(android.view.View)
    java -Dpackage.mode=true -Dpackage.name=tetris.binding -Dgen.closure.depth=0 \
        -jar "$CANGJIE_HOME/tools/bin/java-mirror-gen.jar" \
        --boot-class-path "$android_jar" --class-path "$android_jar" \
        -d "$staging" "${mirror_classes[@]}"

    local sources="$staging/tetris/binding/src"
    if ! compgen -G "$sources/*.cj" > /dev/null; then
        echo "Mirror generator produced no tetris.binding sources" >&2
        return 1
    fi

    # Publish the complete package together so an interrupted run can be retried.
    mv "$sources" "$staging/binding"
    mv "$staging/binding" "$(dirname "$binding")/"
)

interop_lang=$(target_interop_lang_for "$target")
slice=$(cangjie_slice_for "$target")
copy_interop_modules "$interop_lang" "$slice"
if [[ "$interop_lang" == java ]]; then
    generate_android_mirrors
fi
