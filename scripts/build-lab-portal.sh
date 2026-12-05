#!/usr/bin/env bash
# Render proto's landing page from the lab site's canonical template + registry.
# No local fork of the layout, styles or project data is kept in proto-infra.
set -euo pipefail
out="${1:?expected output directory}"
source_rev=c30d48766db653ecc4bbeb042abdf69918dbb6bd
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git -C "$work" init -q
git -C "$work" remote add origin https://github.com/sanchuang-dev/base-prototype.git
git -C "$work" fetch --quiet --no-tags --depth=1 origin "$source_rev"
git -C "$work" checkout --quiet --detach FETCH_HEAD
test "$(git -C "$work" rev-parse HEAD)" = "$source_rev"
(
  cd "$work"
  python3 scripts/render_portal.py
)
mkdir -p "$out"
python3 - "$work/_site/index.html" "$out/index.html" <<'PY'
from pathlib import Path
import sys

src, dst = map(Path, sys.argv[1:])
html = src.read_text(encoding="utf-8")
# Keep the lab template, all 7 registered cards, copy, typography and colors.
# Only hosting destinations differ: our four first-batch apps have live Caddy hosts.
links = {
    'href="https://sanchuang-dev.github.io/ai-mirror/dev/"': 'href="https://ai-mirror.proto.3cgroup.cn/"',
    'href="https://sanchuang-dev.github.io/ai-beauty-mirror/"': 'href="https://beauty-mirror.proto.3cgroup.cn/"',
    'href="https://sanchuang-dev.github.io/ai-hair-mirror/"': 'href="https://hair-mirror.proto.3cgroup.cn/"',
    'href="https://sanchuang-dev.github.io/ai-fitting-mirror/"': 'href="https://fitting-mirror.proto.3cgroup.cn/"',
    # Lingnan remains hosted at lab, not on proto: never emit a broken local route.
    'href="./lingnan/"': 'href="https://lab.3cgroup.cn/lingnan/"',
    'location.replace("./local-life/" + location.hash);': 'location.replace("https://local-life.proto.3cgroup.cn/" + location.hash);',
}
for old, new in links.items():
    if html.count(old) != 1:
        raise SystemExit(f"Expected exactly one upstream link: {old}")
    html = html.replace(old, new, 1)

# These are customer-facing prototype cards, not a GitHub repository directory.
# Keep the upstream lab template unchanged; omit repository actions only on proto.
import re
repo_link = re.compile(
    r'\n\s*<a class="project-repo" href="https://github\.com/sanchuang-dev/[a-z0-9-]+" '
    r'aria-label="查看[^"]+GitHub 仓库">GitHub 项目仓库 ↗</a>'
)
html, removed = repo_link.subn("", html)
if removed != 6 or 'class="project-repo"' in html or 'GitHub 项目仓库 ↗' in html:
    raise SystemExit(f"Unexpected repository-link count or residual action: {removed}")
print(f"PROTO_PORTAL_REPO_LINKS_REMOVED={removed}")

# /d/ is a distribution utility on this host, not an eighth lab prototype.
# Render it with the canonical lab card classes without modifying upstream demos.json.
download_card = """        <a class="project local" href="./d/" aria-label="打开 Android 原型下载中心">
          <div class="art" aria-hidden="true"></div>
          <div class="project-top"><span class="project-id">RESOURCE / 01</span><span class="project-type">版本与安装包</span></div>
          <div class="project-content"><span class="category">ANDROID · PROTOTYPE DOWNLOADS</span>
            <h3>原型下载中心</h3>
            <p class="project-description">下载三创 Android 原型安装包，查看见趣闺蜜机 Dev / Test 测试渠道。安装前请阅读版本与设备要求。</p>
            <div class="chips"><span class="chip">Chromium</span><span class="chip">见趣闺蜜机</span><span class="chip">Dev / Test</span></div>
            <div class="open-link"><span>查看下载</span><span aria-hidden="true">↗</span></div>
          </div>
        </a>"""
grid_end = '\n      </div>\n    </section>\n    <aside class="meta-strip">'
if html.count(grid_end) != 1 or html.count("07 个公开原型") != 1:
    raise SystemExit("Unexpected upstream demo grid or count")
html = html.replace(grid_end, '\n' + download_card + grid_end, 1)
html = html.replace("07 个公开原型", "07 个公开原型 · 01 个下载入口", 1)
if (html.count('class="project ') != 8 or
        "让想法" not in html or
        "先被看见" not in html or
        "三创 · 演示中心" not in html or
        "<!--DEMO_CARDS-->" in html or
        "<!--DEMO_COUNT-->" in html):
    raise SystemExit("Unexpected upstream portal structure")
for expected in ['local-life', 'ai-mirror', 'beauty-mirror', 'hair-mirror', 'fitting-mirror', 'fitness-mirror']:
    if f'https://{expected}.proto.3cgroup.cn/' not in html:
        raise SystemExit(f"Missing local host: {expected}")
dst.write_text(html, encoding="utf-8")
print(f"PROTO_PORTAL_FROM_LAB={src.stat().st_size} upstream_bytes")
print("PROTO_PORTAL_CARDS=", html.count('class="project '), sep="")
print(f"PROTO_PORTAL_WRITTEN={dst}")
PY
