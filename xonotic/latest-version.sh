#!/bin/bash
set -euo pipefail

# Read only the current release heading, never the older downloads or snapshots.
version=$(sed -nE 's/.*<h2[^>]*>Download Xonotic ([0-9]+(\.[0-9]+){1,3})<\/h2>.*/\1/p' "${1:--}")
if [[ ! $version =~ ^[0-9]+(\.[0-9]+){1,3}$ ]]; then
    echo "Expected one stable version on https://xonotic.org/download/" >&2
    exit 1
fi
printf '%s\n' "$version"
