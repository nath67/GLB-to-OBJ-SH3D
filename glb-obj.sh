#!/bin/bash

set -e
function cleanup()
{
    rm -rf "$outdir"
}
trap cleanup EXIT

file="$1"
scale="${2:-1}"

[ -z "$file" ] && { echo "Usage: $0 <file.glb> [scale]"; exit 1; }
[[ ! "$scale" =~ ^[0-9]+(\.[0-9]+)?$ ]] && { echo "Error: The scale must be a valid number (e.g., 100, 1.5, 1)."; exit 1; }
[[ "$file" != *.glb ]] && { echo "Error: Not a GLB file."; exit 1; }

name=$(basename "$file" ".glb")
path=$(realpath "$(dirname "$file")")
outdir="$path/$name"

mkdir -p "$outdir"
gltf-transform copy "$file" "$outdir/$name.gltf"
assimp export "$outdir/$name.gltf" "$outdir/$name.obj"

if ls "$outdir"/*.webp >/dev/null 2>&1; then
    mogrify -format png "$outdir"/*.webp
    rm -f "$outdir"/*.webp
    sed -i 's/\.webp/\.png/g' "$outdir/$name.mtl" 2>/dev/null
fi

rm -f "$outdir/$name.gltf" "$outdir"/*.bin

LC_ALL=C awk -v s="$scale" '/^v / { printf "v %g %g %g\n", $2*s, $3*s, $4*s; next } { print }' "$outdir/$name.obj" > "$outdir/temp.obj"
mv "$outdir/temp.obj" "$outdir/$name.obj"

rm -f "$path/${name}_x${scale}.zip"
(cd "$outdir" && zip -r "../${name}_x${scale}.zip" .)
rm -rf "$outdir"

echo "Success: ${path}/${name}_x${scale}.zip created"