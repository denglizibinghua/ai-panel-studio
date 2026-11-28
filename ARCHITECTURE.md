# AI Panel Studio 架构

## 模块与数据流

- `web/` 是 Vue 单页应用，提供首页、阵容确认页和演播厅。浏览器通过同一站点的 `/api` 调用 Fastify，并通过 SSE 接收增量事件。
- `server/` 负责讨论生命周期、嘉宾、主持调度、总结和 SSE。`server/src/llm/` 读取模型配置并发起 DeepSeek 调用，演示和测试可在入口替换为内置模拟模型。
- `shared/` 是客户端和服务端共用的 Zod schema 与 TypeScript 类型。接口和事件契约在 `specs/001-panel/contracts/`。
- SQLite 保存讨论、嘉宾、发言、事件、共识与分歧等记录。主进程启动时应用迁移，SSE 断线后从 `events` 表补发。业务约束和目录细节见 `AGENTS.md`。

## Docker 和 GitHub Releases

- Dockerfile 生成 `api` 和 `web` 两个镜像。API 镜像以普通用户启动 Node 22，通过锁定的 `tsx` 加载现有 TypeScript 入口。Web 镜像使用 Nginx 提供 Vite 构建产物、处理前端路由刷新，并将 `/api` 和 `/health` 反向代理到内部 API 服务。API 代理关闭响应缓冲，使 SSE 事件能逐条到达浏览器。
- Compose 仅在主机回环地址发布 Web 端口。数据库放在 Compose 命名卷，通过 `AI_PANEL_DB` 指向卷内文件。DeepSeek Key 从运行时环境传入 API 容器。
- GitHub Actions 在标签触发时生成平台对应的安装包。安装包内的 Compose 引用版本标签，镜像由 `docker load` 导入后使用。发布前验证解包、健康检查、路由和浏览器讨论流程。
