# Zeabur 本地项目上传部署

这个项目适合按 Zeabur 的“本地项目/源码上传”方式部署。上传的是仓库源码根目录，不是 `dist/*.tar.gz` 离线包，也不是 `docker-compose*.yml`。

Zeabur 当前不支持直接从 Docker Compose YAML 部署应用服务，所以需要把 PostgreSQL、Redis、Sub2API 拆成独立服务：

1. 在 Zeabur 项目里先创建 PostgreSQL 服务。
2. 再创建 Redis 服务。
3. 添加 Sub2API 服务，选择本地项目上传或连接仓库，上传本仓库根目录。

本仓库已加入：

- `Dockerfile.zeabur`：Zeabur 专用镜像构建文件。
- `zbpack.json`：让 Zeabur 使用 `Dockerfile.zeabur` 构建。
- `zeabur/config.yml`：可在上传前编辑的默认配置模板。
- `zeabur/docker-entrypoint.sh`：适配 Zeabur 的 `PORT` 环境变量，并在首次启动时写入 `/app/data/config.yaml`。

## 推荐变量配置

优先在 Zeabur 的 Variables 页面配置运行时环境变量。环境变量会覆盖 `zeabur/config.yml` 里的同名配置：

```env
RUN_MODE=standard
SERVER_MODE=release
JWT_SECRET=替换为 openssl rand -hex 32 生成的值
TOTP_ENCRYPTION_KEY=替换为 openssl rand -hex 32 生成的值

DATABASE_HOST=Zeabur PostgreSQL 内网 Host
DATABASE_PORT=5432
DATABASE_USER=Zeabur PostgreSQL 用户名
DATABASE_PASSWORD=Zeabur PostgreSQL 密码
DATABASE_DBNAME=Zeabur PostgreSQL 数据库名
DATABASE_SSLMODE=disable

REDIS_HOST=Zeabur Redis 内网 Host
REDIS_PORT=6379
REDIS_PASSWORD=Zeabur Redis 密码，没有密码就留空
REDIS_DB=0
REDIS_ENABLE_TLS=false

TZ=Asia/Shanghai
```

如果 Zeabur 自动注入 `PORT`，不需要手动配置 `SERVER_PORT`；入口脚本会自动把 `PORT` 转成 `SERVER_PORT`。

## 使用 config.yml 配置

如果你想通过文件配置，部署前编辑：

```bash
nano zeabur/config.yml
```

镜像会把它内置到 `/etc/sub2api/config.yaml`，容器首次启动时复制到 `/app/data/config.yaml`。如果你给 `/app/data` 绑定了持久卷，后续重启会继续使用卷里的配置，不会覆盖。

## 本地验证 Zeabur 镜像

```bash
docker build -f Dockerfile.zeabur -t sub2api-zeabur:test .
```

如果本地已有 PostgreSQL 和 Redis，可用环境变量临时测试：

```bash
docker run --rm -p 8080:8080 \
  -e DATABASE_HOST=host.docker.internal \
  -e DATABASE_PORT=5432 \
  -e DATABASE_USER=root \
  -e DATABASE_PASSWORD=你的密码 \
  -e DATABASE_DBNAME=zeabur \
  -e REDIS_HOST=host.docker.internal \
  -e REDIS_PORT=6379 \
  -e JWT_SECRET=$(openssl rand -hex 32) \
  -e TOTP_ENCRYPTION_KEY=$(openssl rand -hex 32) \
  sub2api-zeabur:test
```

启动后访问：

```text
https://你的-zeabur-域名/health
```
