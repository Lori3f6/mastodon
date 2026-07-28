# Mastodon 自定义镜像构建

本项目从 `build-config.sh` 指定的 Mastodon 版本生成 Docker 镜像，并应用帖子、图片和投票限制补丁以及 Bird UI、Tangerine Neue 主题。

Docker、Nginx、Postgres 等服务配置位于 [service-configs](https://github.com/Lori3f6/service-configs)。

## 构建要求

- Bash
- Git
- Docker
- 可访问 GitHub 的网络

`setup.sh` 会删除并重新生成 `mastodon_source/` 和 `tmp/`。这两个目录中的内容不应直接修改。

## 构建步骤

在项目根目录运行：

```bash
bash ./setup.sh
```

脚本会克隆配置中的 Mastodon tag，应用补丁，下载两个主题并写入主题注册和本地化名称。

源码生成后构建两个镜像：

```bash
cd mastodon_source
. ../build-config.sh

docker build --tag "${DOCKER_IMAGE_REPOSITORY}:${BUILD_IMAGE_TAG}" .
docker build --tag "${DOCKER_STREAMING_IMAGE_REPOSITORY}:${BUILD_IMAGE_TAG}" -f ./streaming/Dockerfile .
```

## 生成内容

### 后端限制

| 项目 | 默认值 | 生成值 |
|---|---:|---:|
| 帖子长度 | 500 字符 | 2600 字符 |
| 图片上传大小 | 16 MB | 48 MB |
| 投票选项数量 | 4 | 8 |

### 主题

Bird UI 提供三个入口：

- Auto：根据系统设置选择明暗配色。
- Accessible：无障碍配色。
- Accessible Plus：增强无障碍配色。

Tangerine Neue 提供五个入口：

- Default
- Purple
- Cherry
- Lagoon
- Granite

主题来源：

- [Mastodon Bird UI](https://github.com/ronilaukkarinen/mastodon-bird-ui)
- [Tangerine Neue](https://github.com/mattbirchler/Tangerine-Neue-for-Mastodon)

脚本为两个主题注入英文、芬兰文、简体中文、繁体中文、香港繁体中文和日文名称。Tangerine Granite 在中文中显示为“岩灰”，在日文中显示为“グラナイト”。

## 更新版本

版本变量集中在 `build-config.sh`。更新 Mastodon 或主题前，请按 [VERSION_UPGRADE.md](VERSION_UPGRADE.md) 的流程检查补丁和主题兼容性。
