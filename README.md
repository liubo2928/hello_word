# hello_word

## Hello World 发布测试

页面显示 Hello World 和发布的 Git 提交号。用 `python3 scripts/test.py` 检查页面、安装、升级与回退。脚本依赖 Bash；部署目标为 Linux。

## 首次接入

1. 将仓库推送到 GitHub，默认分支使用 `main`。推送和拉取请求会触发测试。
2. 在火山云的静态 Web 服务下准备一个空的专用目录，例如 `/var/www/html/hello-world-demo`，使部署账号可写，Web 服务可读。该目录只存放此演示。将专用 SSH 公钥配置给部署账号。GitHub 执行器需能访问 SSH 和测试网页。
3. 在仓库 Settings → Environments 下创建 `production`。把发布分支限制为 `main`（仓库套餐支持时）。配置下列环境变量和 Secrets。

| 类型 | 名称 | 内容 |
| --- | --- | --- |
| Variable | DEPLOY_HOST | 服务器的 IPv4 或域名 |
| Variable | DEPLOY_USER | 部署专用 SSH 用户 |
| Variable | DEPLOY_PORT | SSH 端口，可省略，默认 22 |
| Variable | DEPLOY_DIR | 已准备好的绝对路径，末段为 hello-world-demo，其余各段用字母、数字、连字符或下划线 |
| Variable | PAGE_URL | 对应目录的可访问 HTTP(S) 地址，以 / 结尾，访问时直接返回 index.html |
| Secret | DEPLOY_SSH_KEY | 部署专用 SSH 私钥，供非交互登录 |
| Secret | DEPLOY_KNOWN_HOSTS | 通过服务器控制台核验过的 SSH 主机公钥记录，非 22 端口使用 [主机]:端口 格式 |

## 发布和验收

打开仓库 Actions → Hello World → Run workflow，选择 main 并确认。流水线先测试，再通过 SSH 原子替换专用目录中的 index.html。流水线从 PAGE_URL 读取页面，逐字节核对本次版本。页面核对持续失败时尝试恢复上一版，首次部署则撤下新页面。可在 Actions 的 deploy 日志查看结果，浏览器打开 PAGE_URL 查看提交号。

[GitHub 手动触发工作流说明](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow)
