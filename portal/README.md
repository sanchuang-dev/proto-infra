# 原型门户派生产物

本目录不维护独立的 HTML 版式。主站统一复用
[sanchuang-dev/base-prototype](https://github.com/sanchuang-dev/base-prototype)
的 `portal/index.html` + `demos.json`，由
`scripts/build-lab-portal.sh` 取冻结的上游提交、运行其
`scripts/render_portal.py`，输出临时部署产物。

只替换已上线的五个 `*.proto.3cgroup.cn` 入口及原来依赖 lab 路径的两个相对跳转。`proto` 的生成步骤还在原有七个产品卡片后追加一个独立的 `/d/` Android 下载中心入口，保持客户原型计数和上游 `demos.json` 不变。下载页由本仓库 `downloads/index.html` 维护，复用门户的基础色彩值；其实际发布属于独立的 `/d/` 发行工作流，不随门户部署覆盖 APK 或下载页。
任何首页视觉调整应优先在 `base-prototype` 修改，并评审后升级固定提交。
原型本身继续由产品仓库维护，本站仅引用入口。
