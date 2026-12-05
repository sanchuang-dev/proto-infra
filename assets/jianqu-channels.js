/* Resolve existing Launcher release pages at runtime; do not pin APK build numbers here. */
(() => {
  "use strict";
  const channels = [
    { id: "dev", folder: "jianqu-dev", packageName: "jianqu-dev.apk", label: "Dev" },
    { id: "test", folder: "jianqu-test", packageName: "jianqu-test.apk", label: "Test" }
  ];
  for (const channel of channels) {
    const container = document.querySelector('[data-channel="' + channel.id + '"]');
    if (!container) continue;
    const button = container.querySelector("[data-apk]");
    const version = container.querySelector("[data-version]");
    const indexUrl = new URL("../" + channel.folder + "/", document.baseURI);
    const failureText = "暂时无法读取最新包。请打开渠道页面查看版本与下载。";
    (async () => {
      try {
        const response = await fetch(indexUrl.href, {
          cache: "no-store", credentials: "same-origin"
        });
        if (!response.ok) throw new Error("Channel HTTP " + response.status);
        const html = await response.text();
        const doc = new DOMParser().parseFromString(html, "text/html");
        const apkLink = [...doc.querySelectorAll('a[href]')].map(a => {
          try { return new URL(a.getAttribute("href"), indexUrl.href); }
          catch (_) { return null; }
        }).find(url => url &&
          url.protocol === indexUrl.protocol &&
          url.origin === indexUrl.origin &&
          url.pathname.startsWith(indexUrl.pathname) &&
          url.pathname.endsWith("/" + channel.packageName) &&
          !url.search && !url.hash
        );
        if (!apkLink) throw new Error("Channel has no valid APK link");
        const description = doc.querySelector("p")?.textContent?.trim() || "";
        const build = /\bbuild\s*(\d+)/i.exec(description);
        version.textContent = build
          ? "当前 Build " + build[1] + " · " + channel.label + " 渠道"
          : "当前渠道已提供 APK；版本详情见渠道页面";
        button.href = apkLink.href;
        button.textContent = "下载 " + channel.label + " APK ↓";
        button.setAttribute("download", channel.packageName);
      } catch (_) {
        version.textContent = failureText;
      }
    })();
  }
})();
