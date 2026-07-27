# Mastodon 自定义服务端构建与补丁项目

本项目基于 `build-config.sh` 中配置的 Mastodon 版本，用于编译和构建包含参数调优与现代化主题的自定义 Mastodon Docker 镜像（面向 [melon.blue](https://melon.blue) 部署）。

Docker、Nginx、Postgres 等服务配置文件已归档至 [service-configs](https://github.com/Lori3f6/service-configs)。

---

## 构建指南

### 1. 构建源代码
在项目根目录下运行配置脚本。此脚本将拉取 mastodon 源码并安装补丁（修改字数/投票限制/安装主题）：
```bash
sh ./setup.sh
```

### 2. 编译 Docker 镜像
patch 完成后，进入生成的源码目录并编译：
```bash
cd mastodon_source

# 读取统一版本配置
. ../build-config.sh

# 编译主服务镜像
docker build --tag "${DOCKER_IMAGE_REPOSITORY}:${BUILD_IMAGE_TAG}" .

# 编译 Streaming 服务镜像
docker build --tag "${DOCKER_STREAMING_IMAGE_REPOSITORY}:${BUILD_IMAGE_TAG}" -f ./streaming/Dockerfile .
```

## 当前修改如下

### 1. 限制调整
在 patch.sh (项目根目录下) 中对以下后端文件限制进行了修改：
*   **最大嘟文长度**：500 字符 -> 2600 字符。
*   **图片上传上限**：16MB -> 48MB。
*   **投票选项限制**：4 个选项 -> 8 个选项。

### 2. 主题集成
*   **[Bird UI Theme](https://github.com/ronilaukkarinen/mastodon-bird-ui)**：
    *   克隆自 [Roni Laukkarinen / mastodon-bird-ui](https://github.com/ronilaukkarinen/mastodon-bird-ui)。
    *   内置支持 Auto (自动深浅色)、Accessible (无障碍) 和 Accessible Plus (无障碍强化) 三种变体。
    *   支持了多语言翻译别名。
*   **[Tangerine Neue Theme](https://github.com/mattbirchler/Tangerine-Neue-for-Mastodon)**：
    *   克隆自新维护分支 [Matt Birchler / Tangerine-Neue-for-Mastodon](https://github.com/mattbirchler/Tangerine-Neue-for-Mastodon)。
    *   内置 Orginal、Purple、Cherry、Lagoon、Granite 五种色彩变体。
    *   支持了多语言翻译别名。
