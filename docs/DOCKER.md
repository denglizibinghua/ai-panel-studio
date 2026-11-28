# 用 Docker 运行 AI Panel Studio

启动后在浏览器里发起一场 AI 圆桌讨论。第一次可以用内置模拟模型，走完生成嘉宾、进入演播厅和查看总结的流程，无需申请 Key。

## 从 GitHub Releases 安装

1. 启动 Docker Desktop，或准备启用了 Docker Compose 的 Linux Docker Engine。运行 `docker compose version` 确认 Compose 可用。Windows 上使用 Linux 容器模式。
2. 在 [GitHub Releases](https://github.com/denglizibinghua/ai-panel-studio/releases) 的 **Assets** 下载安装包。Intel 或 AMD 电脑选 `linux-amd64.zip`，Apple Silicon 或其他 ARM64 设备选 `linux-arm64.zip`。可以用 `docker version --format '{{.Server.Os}}/{{.Server.Arch}}'` 确认当前 Docker 引擎的平台。
3. 把 ZIP 解压到一个目录，在该目录打开终端，导入镜像。

   ```text
   docker load -i images.tar.gz
   ```

4. 复制 `.env.example` 为 `.env`。Windows PowerShell 运行 `Copy-Item .env.example .env`，macOS 或 Linux 运行 `cp .env.example .env`。编辑 `.env`，将 `FAKE_LLM` 改成 `1`。
5. 启动服务。

   ```text
   docker compose up -d --wait
   ```

6. 打开 [http://127.0.0.1:8080](http://127.0.0.1:8080)，点击「发起新讨论」，输入议题后生成嘉宾，再确认进入演播厅。打开 [健康检查](http://127.0.0.1:8080/health) 可查看后端状态，`db: "ok"` 表示数据库连接正常。无 Key 的演示模式会显示 `llm: "missing"`。

## 使用真实 DeepSeek 模型

在 `.env` 中填入自己的 `DEEPSEEK_API_KEY`，将 `FAKE_LLM` 改成 `0`，然后再次运行 `docker compose up -d --wait` 应用配置。模型默认为 `deepseek-flash`，可用 `DEEPSEEK_MODEL` 覆盖。再次查看 `/health`，`llm: "configured"` 表示服务已读到 Key。新发起一场讨论即可验证模型是否能正常响应。

`.env` 应保存在自己的电脑上。网站默认只绑定 `127.0.0.1`，仅当前电脑可访问。

## 停止、升级和排查

- `docker compose down` 停止并移除容器，讨论记录保存在名为 `ai-panel-studio_data` 的 Docker 卷中。下次启动时会继续使用原有记录。
- 更新时下载新版安装包，导入新版镜像，把原来的 `.env` 复制到新版解压目录，再从新版目录执行 `docker compose up -d --wait`。继续使用同一 Docker 引擎时，Compose 会自动复用原数据卷。
- 如果 `8080` 已被占用，在 `.env` 里改 `PANEL_PORT`，重新运行启动命令，并用新端口打开页面。
- `docker compose ps` 查看服务状态，`docker compose logs --tail=80 api web` 查看近 80 行日志。

## 从源码构建

在仓库根目录复制并编辑 `.env`，然后运行以下命令。本地构建会下载基础镜像和依赖。

```text
docker compose -f compose.yaml -f compose.build.yaml build
docker compose up -d --wait
```

构建完成后同样打开 `http://127.0.0.1:8080`。维护者向 GitHub 推送 `vX.Y.Z` 标签后，Actions 会分别构建、启动并验证两种平台的安装包。两种平台都通过后才会发布 Release，并附上 `SHA256SUMS.txt`。

如果标签已经在 GitHub 上且没有自动触发，可在仓库 **Actions → Docker Release → Run workflow** 输入该标签，手动执行同一套验证和发布流程。
