# 应用下载中心

`/d/` 展示两个独立应用：3C Chromium、见趣 · 闺蜜机。
每个应用均有独立静态详情页面，层级为：
`/ → /d/ → /d/chromium/` 或 `/d/jianqu/`。
所有页面带返回上级与导航到首页的入口。

- Chromium：`/d/chromium/` 的 `../3c.apk` 指向已发布的固定签名文件。
- 见趣：`/d/jianqu/` 实时读取已有
  `/d/jianqu-dev/` 和 `/d/jianqu-test/` 渠道索引。
  仅通过同源、同渠道目录、正确 APK 文件名的链接校验才使用直链；
  异常时仍可进入渠道页获取最新包。
- 旧的「闺蜜机 · 小暖原型」仅从界面移除；历史 `/d/jianqu.apk` 二进制
  暂保留，避免无授权破坏历史外链。
- 没有 Prod 渠道时不显示 Prod。

Web 层消费仓库内固定版本的 `assets/com-design.css`，页面间样式共用
`assets/downloads.css`，不是两套设计 Token。

页面由 `scripts/build-site.sh` 连同原型门户统一生成，
`scripts/install-proto-site.sh` 按文件允许列表发布 HTML 与 CSS。
签名 APK 更新与页面部署解耦，避免重发 APK 覆盖渠道列表。
