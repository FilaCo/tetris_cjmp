#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/utils.sh"
TARGET_TRIPLE=${1:?expected a mobile target triple}

copy_interop_libs() {
    local dest
    dest="$WORKSPACE_ROOT/target/java"
    local cjMods
    cjMods="$(cjmods_for "$TARGET_TRIPLE")"
    local cjLibs
    cjLibs="$(cjlibs_for "$TARGET_TRIPLE")"

    mkdir -p "$dest"

    cp "$cjMods"/java.* "$dest/"
    # Force JNI_OnLoad into libtetris so the loader and the game share one runtime.
    ld.lld -r --whole-archive "$cjLibs/libjava.internalFFI.a" -o "$dest/java-ffi.o"
}

generate_bindings() (
    local android_jar
    android_jar="${ANDROID_HOME:?set ANDROID_HOME to the Android SDK}/platforms/android-37.0/android.jar"
    if [[ ! -f "$android_jar" ]]; then
        die "Missing Android platform jar: $android_jar"
        return 1
    fi

    local dest
    dest="$WORKSPACE_ROOT/tetris/src/android/java/ui"
    local staging
    local -a binding_classes
    binding_classes=(
        android.content.Context
        android.content.SharedPreferences
        android.content.SharedPreferences\$Editor
        android.content.res.Resources
        android.content.res.AssetManager
        android.util.DisplayMetrics
        android.graphics.{Bitmap,BitmapFactory,Canvas,Paint,Paint\$Align,Path,Path\$Direction,Rect,RectF,Typeface}
        android.graphics.drawable.{Drawable,GradientDrawable}
        android.view.{View,View\$OnClickListener,ViewGroup,ViewGroup\$LayoutParams,MotionEvent,ViewPropertyAnimator}
        android.widget.{FrameLayout,FrameLayout\$LayoutParams,TextView,Button,LinearLayout,LinearLayout\$LayoutParams,ScrollView}
        java.io.InputStream
        java.lang.Runnable
        java.lang.CharSequence java.lang.StringBuilder
        android.view.ViewGroup\$MarginLayoutParams
        android.view.InputEvent
        android.view.Gravity
    )

    mkdir -p "$WORKSPACE_ROOT/target"
    staging=$(mktemp -d "$WORKSPACE_ROOT/target/android-bindings.XXXXXX")
    trap 'rm -rf "$staging"' EXIT

    java -Dpackage.mode=true -Dpackage.name=tetris.ui -Dgen.closure.depth=0 \
        -jar "$CANGJIE_HOME/tools/bin/java-mirror-gen.jar" \
        --boot-class-path "$android_jar" --class-path "$android_jar" \
        -d "$staging" "${binding_classes[@]}"

    mkdir -p "$dest"
    rm -f "$dest"/generated_*.cj
    for source in "$staging/tetris/ui/src/"*.cj; do
        { echo 'features {user.tetris.android, os.android}'; cat "$source"; } > "$dest/generated_${source##*/}"
    done
)

copy_interop_libs
generate_bindings
