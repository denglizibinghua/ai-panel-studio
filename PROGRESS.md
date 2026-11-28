# 项目进度

## 2026-11-28 · Docker 与 GitHub Releases

- 新增 Docker Compose 安装入口、Nginx 静态站点与 API 代理、SQLite 命名卷和预构建镜像打包脚本。README 和 `docs/DOCKER.md` 提供演示模式、真实 DeepSeek、启动、升级和日志命令。
- 发布工作流对 `vX.Y.Z` 标签构建 Linux amd64 和 arm64 安装包。各平台从 ZIP 导入镜像，再检查健康接口、静态路由和两条 Playwright 浏览器用例，全部通过后发布安装包和 SHA-256 校验清单。
- 本地 `pnpm check` 通过 17 个文件、110 条测试。`pnpm -C web build` 通过。开发模式 `pnpm e2e` 连跑两轮，每轮 2 条通过。
- Windows Docker Desktop 的 Linux amd64 引擎完成 Compose 构建、打包、ZIP 解包、镜像重新导入和 `docker compose up -d --wait`。`/health` 返回 `db: "ok"`，直接访问演播厅子路径成功，重建容器后原讨论与总结仍在。以 `PANEL_E2E_BASE_URL` 指向安装包启动的服务，`pnpm e2e` 两条均通过。`actionlint` 校验发布工作流通过。
- [v0.1.0](https://github.com/denglizibinghua/ai-panel-studio/releases/tag/v0.1.0) 已公开发布。首次标签未生成自动运行，通过手动入口执行了同一套流程。GitHub Actions 的 amd64、arm64 安装验证和发布均通过，`SHA256SUMS.txt` 与 GitHub 记录的两个 ZIP 摘要一致。见 [发布运行记录](https://github.com/denglizibinghua/ai-panel-studio/actions/runs/46126833148)。
- 本轮发布验收使用内置模拟模型。真实 DeepSeek 调用的既有证据见 `docs/WORK_REPORT.md`。
