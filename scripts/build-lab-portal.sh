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

# Proto has its own hosting shell and shared Com Design stylesheet.
# Project data and all seven prototype cards continue to come from upstream.
styles = '<link rel="stylesheet" href="./assets/com-design.css">\n  <link rel="stylesheet" href="./assets/site.css">'
if html.count("</style>") != 1:
    raise SystemExit("Unexpected upstream stylesheet")
html = html.replace("</style>", "</style>\n  " + styles, 1)
if html.count('content="#f7f6f1"') != 1:
    raise SystemExit("Unexpected theme-color")
html = html.replace('content="#f7f6f1"', 'content="#F7F8FC"', 1)
html = html.replace("三创 · 客户演示中心", "三创 · 原型体验中心", 1)
html = html.replace("三创 · 演示中心", "三创 · 原型体验中心", 1)
html = html.replace('<body>', '<body>\n  <a class="skip-link" href="#collection-title">跳转到项目列表</a>', 1)
header = '<div class="head-right"><span class="head-dot" aria-hidden="true"></span><span>交互原型展示</span></div>'
nav = '<nav class="portal-nav" aria-label="主导航"><a href="#collection-title" aria-current="page">探索原型</a><a href="./d/">应用下载 <span aria-hidden="true">↗</span></a></nav>'
if html.count(header) != 1:
    raise SystemExit("Unexpected upstream header")
html = html.replace(header, nav, 1)
resource = """    <section class="resource-zone" aria-labelledby="download-title">
      <div class="resource-art" aria-hidden="true"></div>
      <div>
        <p class="resource-eyebrow">APPS / DISTRIBUTION</p>
        <h2 id="download-title" class="resource-title">应用下载</h2>
        <p class="resource-description">查看 Chromium 与见趣闺蜜机的 Android 安装包、版本和测试渠道。</p>
      </div>
      <a class="resource-link" href="./d/">选择应用 <span aria-hidden="true">↗</span></a>
    </section>
"""
boundary='    </section>\n    <aside class="meta-strip">'
if html.count(boundary) != 1:
    raise SystemExit("Unexpected upstream grid boundary")
html = html.replace(boundary, '    </section>\n' + resource + '    <aside class="meta-strip">', 1)
if (html.count('class="project ') != 7 or
        html.count('href="./d/"') != 2 or
        "让想法" not in html or
        "先被看见" not in html or
        "三创 · 原型体验中心" not in html or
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
