#!/usr/bin/env python3
"""Offline contract checks for the proto portal and app download UI."""
from __future__ import annotations

from html.parser import HTMLParser
from pathlib import Path
import sys
from urllib.parse import urljoin, urlsplit

class Scan(HTMLParser):
    def __init__(self):
        super().__init__()
        self.anchors: list[tuple[str, dict[str,str]]] = []
        self.styles: list[str] = []
        self.scripts: list[str] = []
    def handle_starttag(self, tag, attrs):
        props = dict(attrs)
        if tag == "a":
            self.anchors.append((props.get("href", ""), props))
        if tag == "link" and props.get("rel") == "stylesheet":
            self.styles.append(props["href"])
        if tag == "script" and props.get("src"):
            self.scripts.append(props["src"])

def require(condition, message):
    if not condition:
        raise AssertionError(message)

root = Path(sys.argv[1]).resolve()
portal = (root / "index.html").read_text(encoding="utf-8")
hub = (root / "d/index.html").read_text(encoding="utf-8")
chromium = (root / "d/chromium/index.html").read_text(encoding="utf-8")
jianqu = (root / "d/jianqu/index.html").read_text(encoding="utf-8")
com = (root / "assets/com-design.css").read_text(encoding="utf-8")
site = (root / "assets/site.css").read_text(encoding="utf-8")
downloads = (root / "assets/downloads.css").read_text(encoding="utf-8")
js = (root / "assets/jianqu-channels.js").read_text(encoding="utf-8")
require(com.count("--com-brand-500: #5B5EF7") == 1, "Com Design primary not pinned")
require(com.count("--com-accent-500: #16BFD3") == 1, "Com Design accent not pinned")
require("--com-neutral-50: #F7F8FC" in com, "Com Design neutral not pinned")
require("--com-radius-12: 12px" in com, "Com Design radius not pinned")
require("var(--com-brand-500)" in downloads or "var(--color-primary)" in downloads, "download CSS does not use canonical tokens")
require("var(--color-surface)" in site, "portal CSS does not use canonical tokens")
require(portal.count('class="project ') == 7, "expected 7 upstream product cards")
require("class=\"resource-zone\"" in portal and 'href="./d/"' in portal, "separate resource link missing")
require("三创 · 原型体验中心" in portal, "portal naming is stale")
require("闺蜜机 · 小暖原型" not in hub and "jianqu.apk" not in hub, "legacy preview still listed")
require("三创原型下载" not in hub, "old download title still visible")
require("href=\"./chromium/\"" in hub and "href=\"./jianqu/\"" in hub, "app routes missing")
require('href="../3c.apk"' in chromium, "signed Chromium URL not preserved")
require("data-channel=\"dev\"" in jianqu and "data-channel=\"test\"" in jianqu, "separate env channels missing")
require("data-channel=\"prod\"" not in jianqu, "production channel invented")
require('href="../jianqu-dev/"' in jianqu and 'href="../jianqu-test/"' in jianqu, "channel fallback broken")
require('cache: "no-store"' in js and "DOMParser" in js, "channel latest lookup missing")
require("url.origin === indexUrl.origin" in js and "url.pathname.startsWith(indexUrl.pathname)" in js, "channel APK link validation missing")
for rel in ["index.html", "d/index.html", "d/chromium/index.html", "d/jianqu/index.html"]:
    page = root / rel
    parsed = Scan()
    parsed.feed(page.read_text(encoding="utf-8"))
    require(parsed.styles == [
        ("./assets/com-design.css" if rel == "index.html" else "../assets/com-design.css" if rel == "d/index.html" else "../../assets/com-design.css"),
        ("./assets/site.css" if rel == "index.html" else "../assets/downloads.css" if rel == "d/index.html" else "../../assets/downloads.css")
    ], f"wrong Com Design stylesheet paths in {rel}")
    base_url = "https://proto.3cgroup.cn/" + ("" if rel == "index.html" else rel.rsplit("/", 1)[0] + "/")
    for item in parsed.styles + parsed.scripts + [href for href,_ in parsed.anchors]:
        resolved = urlsplit(urljoin(base_url, item))
        if resolved.netloc != "proto.3cgroup.cn" or resolved.path.startswith("/d/jianqu-dev/") or resolved.path.startswith("/d/jianqu-test/"):
            continue
        if resolved.path == "/d/3c.apk":
            continue  # Existing immutable artifact is published independently
        target = root / resolved.path.lstrip("/")
        if resolved.path.endswith("/"):
            target = target / "index.html"
        require(target.is_file(), f"broken static link in {rel}: {item}")
    if rel != "index.html":
        require(any(href.startswith("../") or href == "./" for href,_ in parsed.anchors), f"no return navigation in {rel}")
print("PROTO_UI_CONTRACTS=PASS;PROJECTS=7;APPS=2;CHANNELS=dev,test;LEGACY_HIDDEN=yes")
