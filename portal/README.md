# Proto 原型体验中心

本站是 `proto.3cgroup.cn` 的静态入口，原型项目清单和卡片内容仍来自固定版本
[`sanchuang-dev/base-prototype`](https://github.com/sanchuang-dev/base-prototype)
的 `portal/index.html` + `demos.json`。每次执行 `scripts/build-lab-portal.sh`
取固定上游 SHA 并生成七个项目卡；`assets/site.css` 只覆盖 Proto 入口的 Web 展现，
不会回写上游清单，也不再把下载资源伪装成第八个原型。

Com Design Web 语义 Token 取自
[`dangjingtao/com-design`](https://github.com/dangjingtao/com-design)
`design-source/colors_and_type.css` 固定提交
`275f69edc46c559429cd7435f8be491db79e52db`，
以 `assets/com-design.css` 快照消费。不得手动分叉 Token 取值；
版本升级时从新的 canonical source 重新导出、核验并评审。

`scripts/build-site.sh <out-dir>` 是统一构建入口，输出：

- `/index.html`：7 个原型项目 + 独立的应用下载导航与资源区
- `/assets/`：Com Design 源 Token、门户 / 下载 UI 样式与渠道解析脚本
- `/d/index.html`：两款应用列表
- `/d/chromium/index.html`：Chromium 当前固定已签名 APK 详情
- `/d/jianqu/index.html`：见趣 Launcher Dev / Test 环境选择

`/d/jianqu-dev/` 和 `/d/jianqu-test/` 是 Launcher CI 拥有的真实
签名 APK 最新索引。详情页从它们的公开 HTML 读取最新版 APK URL；
解析失败时保留前往渠道页的可用回退路径。绝不硬编码当日版本号，
也不展示不存在的 Prod 包。

## 发布边界

`deploy-portal.yml` 仅发布首页、Web 样式和三张下载界面 HTML。
服务器侧 `install-proto-site.sh` 有显式的允许写入清单，不触碰
`/d/3c.apk`、历史 `/d/jianqu.apk` 或
`/d/jianqu-{dev,test}/` 的任何文件。

`deploy-android-download.yml` 只负责固定哈希的 Chromium APK；
它不能再覆盖下载页 HTML。Launcher 的 Dev/Test 发布器只能维护各渠道目录，
新版下载中心由 `proto-infra` 维护。正式上线前必须先晋级
`sanchuang-dev/jianqu-senior-agent` 的兼容发行脚本
（Issue #69 / 对应 PR），避免旧发行器改写新版主页。

遵循 `feat/* → dev → test → prod`，Prod 发布还需明确批准、部署
与公网烟测；不要从 PR 或 dev/test 自动发布生产页。

## 视觉规则

品牌主色只用于主导航激活、关键动作和链接；Accent Cyan 用于小面积
视觉艺术与信息点缀。普通 Card 使用 Neutral 背景及 12px 圆角，
不填大块 Brand，不使用 Success/Warning/Danger 做任意装饰。
