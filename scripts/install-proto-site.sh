#!/usr/bin/env bash
# Install only the portal and download UI. Signed APKs and channel indexes are not owned here.
set -euo pipefail
stage="${1:?staging directory required}"
root=/srv/proto/portal/current
[[ "$stage" =~ ^/tmp/proto-portal\.[A-Za-z0-9]+$ ]] || {
  echo "PROTO_SITE_INSTALL=invalid_staging_path" >&2; exit 1;
}
test -d "$stage" && test ! -L "$stage"
test -s "$root/index.html" && test ! -L "$root"
files=(
  assets/com-design.css
  assets/site.css
  assets/downloads.css
  assets/jianqu-channels.js
  d/chromium/index.html
  d/jianqu/index.html
  d/index.html
  index.html
)
for dir in "$root/assets" "$root/d" "$root/d/chromium" "$root/d/jianqu"; do
  if [[ -L "$dir" ]]; then
    echo "PROTO_SITE_INSTALL=unsafe_symlink_dir" >&2; exit 1;
  fi
  install -d -m 0755 "$dir"
done
# Preflight all sources and targets before touching the published tree.
for path in "${files[@]}"; do
  test -s "$stage/$path" && test ! -L "$stage/$path"
  test ! -L "$root/$path" || {
    echo "PROTO_SITE_INSTALL=unsafe_destination" >&2; exit 1;
  }
done
# Assets first, page links second, root last. No clean, rm, or directory replacement.
for path in "${files[@]}"; do
  install -m 0644 "$stage/$path" "$root/$path.next"
  mv -f "$root/$path.next" "$root/$path"
done
echo "PROTO_SITE_INSTALL=updated_pages_and_styles_only"
echo "PROTO_SITE_APKS_AND_CHANNEL_DIRS=untouched"
