#!/bin/sh
# Packs one platform's release archive:
#
#   scripts/package-release.sh BINARY TAG OS ARCH [OUT_DIR]
#
# writes OUT_DIR/tkmp-TAG-OS-ARCH.tar.gz (OUT_DIR defaults to dist), holding
# one folder:
#
#   tkmp/bin/tkmp       the binary
#   tkmp/lua/tkmp.lua   the Rex plugin, which finds bin/tkmp beside it
#   tkmp/README.md, LICENSE, licenses/
#
# OS is darwin or linux and ARCH is arm64 or amd64, the names rexpkg asks
# for. The release workflow runs this once per platform.
set -eu

if [ $# -lt 4 ]; then
  echo "usage: $0 BINARY TAG OS ARCH [OUT_DIR]" >&2
  exit 2
fi
binary=$1 tag=$2 os=$3 arch=$4 out=${5:-dist}

case "$os" in darwin | linux) ;; *) echo "$0: OS must be darwin or linux, not $os" >&2; exit 2 ;; esac
case "$arch" in arm64 | amd64) ;; *) echo "$0: ARCH must be arm64 or amd64, not $arch" >&2; exit 2 ;; esac
[ -f "$binary" ] || { echo "$0: no binary at $binary" >&2; exit 1; }

root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$out"
out=$(cd "$out" && pwd)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

mkdir -p "$stage/tkmp/bin" "$stage/tkmp/lua" "$stage/tkmp/licenses"
cp "$binary" "$stage/tkmp/bin/tkmp"
chmod 755 "$stage/tkmp/bin/tkmp"
cp "$root/rex/tkmp.lua" "$stage/tkmp/lua/tkmp.lua"
cp "$root/README.md" "$root/LICENSE" "$stage/tkmp/"
# The binary embeds these fonts and Pele, so their licenses travel with it.
cp "$root/assets/fonts/Inter-LICENSE.txt" "$root/assets/fonts/JetBrainsMono-OFL.txt" \
  "$root/assets/Pele-LICENSE" "$stage/tkmp/licenses/"

archive="$out/tkmp-$tag-$os-$arch.tar.gz"
# COPYFILE_DISABLE keeps macOS tar from adding ._ files for extended attributes.
COPYFILE_DISABLE=1 tar -czf "$archive" -C "$stage" tkmp
echo "$archive"
