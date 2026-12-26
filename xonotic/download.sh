#!/bin/bash
set -euo pipefail

version=${XONOTIC_VERSION:-$(bash latest-version.sh download.html)}
[[ $version =~ ^[0-9]+(\.[0-9]+){1,3}$ ]] || { echo "Invalid XONOTIC_VERSION" >&2; exit 1; }
archive="xonotic-$version.zip"
base=https://dl.xonotic.org
echo "Building Xonotic $version"
curl -fsSL --retry 3 "$base/xonotic-$version.sha512" -o checksums
# The upstream manifest also lists source, mapping and high-resolution archives.
hash=$(awk -v file="$archive" '$2 == file { print $1 }' checksums)
[[ $hash =~ ^[[:xdigit:]]{128}$ ]] || { echo "Missing or ambiguous checksum for $archive" >&2; exit 1; }
curl -fsSL --retry 3 "$base/$archive" -o "$archive"
printf '%s  %s\n' "$hash" "$archive" | sha512sum --check -
unzip -q "$archive" Xonotic/xonotic-linux64-dedicated 'Xonotic/data/*.pk3' -x '*-music.pk3'
test -x Xonotic/xonotic-linux64-dedicated
printf '%s\n' "$version" > Xonotic/VERSION
rm "$archive"
