#!/usr/bin/env bash
# Build the proto portal and app download UI as one static site.
# Canonical app catalog still comes from pinned base-prototype; the Web
# design-token snapshot is from the pinned Com Design canonical source.
set -euo pipefail
out="${1:?expected output directory}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bash "$root/scripts/build-lab-portal.sh" "$out"
mkdir -p "$out/assets" "$out/d/chromium" "$out/d/jianqu"
for file in com-design.css site.css downloads.css jianqu-channels.js; do
  test -s "$root/assets/$file"
  cp "$root/assets/$file" "$out/assets/$file"
done
for path in index.html chromium/index.html jianqu/index.html; do
  test -s "$root/downloads/$path"
  cp "$root/downloads/$path" "$out/d/$path"
done
python3 "$root/scripts/test-proto-site.py" "$out"
echo "PROTO_SITE_BUILT=$out"
