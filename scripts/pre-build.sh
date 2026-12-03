#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/utils.sh"

target=${1:?expected a mobile target triple}
interop_lang=$(target_interop_lang_for "$target")
slice=$(cangjie_slice_for "$target")
modules="${CANGJIE_HOME:?set CANGJIE_HOME to the mobile SDK}/modules/$slice"

# cjpm expects binary modules in a directory named after their root package.
dest="$WORKSPACE_ROOT/target/$target/interop/$interop_lang"
mkdir -p "$dest"
cp "$modules"/"$interop_lang".* "$dest/"

[[ "$interop_lang" == java ]] || exit 0

platform_jar=platforms/android-37.0/android.jar
android_sdk=${ANDROID_HOME:-}
properties="$WORKSPACE_ROOT/androidApp/local.properties"
if [[ -z "$android_sdk" || ! -f "$android_sdk/$platform_jar" ]] && [[ -f "$properties" ]]; then
    android_sdk=$(sed -n 's/^[[:space:]]*sdk\.dir[[:space:]]*=[[:space:]]*//p' "$properties" | tr -d '\r')
fi
android_jar="$android_sdk/$platform_jar"
if [[ -z "$android_sdk" || ! -f "$android_jar" ]]; then
    echo "Cannot find $platform_jar via ANDROID_HOME or sdk.dir in $properties" >&2
    exit 1
fi

staging_dir=$(mktemp -d "$WORKSPACE_ROOT/target/$target/android-mirrors.XXXXXX")
trap 'rm -rf "$staging_dir"' EXIT
java -Dpackage.mode=true -Dpackage.name=shared.binding \
    -Djar.mode=true -Dgen.closure.depth=1 \
    -jar "$CANGJIE_HOME/tools/bin/java-mirror-gen.jar" \
    --boot-class-path "$android_jar" --class-path "$android_jar" \
    -d "$staging_dir" "$android_jar"

sources="$staging_dir/shared/binding/src"
grep -Fxq '@Java["android.view.View"]' "$sources/View.cj" || {
    echo "Missing generated mirror for android.view.View" >&2
    exit 1
}
find "$sources" -type f -name '*.cj' -exec perl -0777 -pi -e '
    s/^package shared\.binding$/features {os.android}\npackage shared.binding/m
        or die "Missing shared.binding package in $ARGV\n";
' {} +

# Preserve timestamps on identical sources for incremental cjpm builds.
rsync -rc --delete-after "$sources/" "$WORKSPACE_ROOT/shared/src/android/binding/"
