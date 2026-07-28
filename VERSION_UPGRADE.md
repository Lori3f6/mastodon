# 版本更新指南

本文用于更新 Mastodon 源码、主题版本和 Docker 镜像。版本配置集中在 `build-config.sh`，生成的 `mastodon_source/` 和 `tmp/` 不纳入版本控制。

## 更新前确认

- [ ] 确定要更新的 Mastodon tag。
- [ ] 确定是否同时更新 Bird UI 或 Tangerine Neue。
- [ ] 阅读目标 Mastodon 版本的发布说明，确认 Ruby、Node.js、数据库、Redis 和 Docker 构建要求没有变化。
- [ ] 检查工作区状态，确认没有需要保留的脚本或配置修改。

```bash
git status --short
sed -n '1,160p' build-config.sh
```

## 修改版本配置

只在 `build-config.sh` 修改版本变量：

| 变量 | 用途 |
|---|---|
| `MASTODON_VERSION` | Mastodon 版本号。 `MASTODON_TAG` 会由它生成。 |
| `BIRD_UI_VERSION` | Bird UI 使用的 tag。 |
| `TANGERINE_UI_VERSION` | Tangerine Neue 使用的 tag。 |
| `CUSTOM_BUILD_METADATA` | 写入 Dockerfile 的自定义版本后缀。 |
| `DOCKER_IMAGE_REPOSITORY` | 主服务镜像仓库。 |
| `DOCKER_STREAMING_IMAGE_REPOSITORY` | Streaming 镜像仓库。 |

`BUILD_IMAGE_TAG` 由 Mastodon tag 和自定义后缀生成，不要在其他文件重复填写镜像 tag。配置文件必须保持为可由 Bash source 的变量赋值文件，不要加入 JSON、YAML 或外部运行时依赖。

如果只更新 Mastodon，就不要修改主题版本。只有确认主题与目标 Mastodon 版本兼容时，才更新主题变量。

## 重新生成源码

在项目根目录运行：

```bash
bash ./setup.sh
```

脚本会按配置执行以下操作：

1. 删除并重新创建 `mastodon_source/` 和 `tmp/`。
2. 克隆 `MASTODON_TAG` 对应的 Mastodon 源码。
3. 应用 `patch.sh` 中的后端补丁和 Dockerfile 补丁。
4. 下载指定版本的主题，注册主题入口并注入本地化名称。

不要直接修改生成的源码。若上游文件结构发生变化，应修改补丁脚本中的锚点，再重新运行 `setup.sh`。

## 检查 Mastodon 补丁锚点

`patch.sh` 使用 `safe_replace` 做字面量替换。每次 Mastodon 升级后，都要确认以下搜索字符串仍存在；如果上游已经调整了写法，应根据目标版本源码更新搜索字符串和对应文件路径。

| 目的 | 文件 | 原始锚点 | 目标值 |
|---|---|---|---|
| 帖子长度 | `app/validators/status_length_validator.rb` | `MAX_CHARS = 500` | `MAX_CHARS = 2600` |
| 图片上传大小 | `app/models/media_attachment.rb` | `IMAGE_LIMIT = 16` | `IMAGE_LIMIT = 48` |
| 投票选项数量 | `app/validators/poll_options_validator.rb` | `MAX_OPTIONS      = 4` | `MAX_OPTIONS      = 8` |
| Docker 构建元数据 | `Dockerfile` | `ARG MASTODON_VERSION_METADATA=""` | `CUSTOM_BUILD_METADATA` 和 `DOCKER_IMAGE_REPOSITORY` 生成的内容 |

不要使用原始 `sed -i`。替换必须使用项目已有的 `safe_replace`，以便在锚点失效时终止构建。

## 检查主题集成

### Bird UI

- [ ] 主题源码已检出 `BIRD_UI_VERSION` 指定的 tag。
- [ ] `app/javascript/styles/mastodon-bird-ui/` 已包含主题文件。
- [ ] 以下入口文件存在：
  - `mastodon-bird-ui-auto.scss`
  - `mastodon-bird-ui-accessible.scss`
  - `mastodon-bird-ui-accessible-plus.scss`
- [ ] `config/themes.yml` 包含三个主题 key，且每个 key 只出现一次。

### Tangerine Neue

- [ ] 主题源码已检出 `TANGERINE_UI_VERSION` 指定的 tag。
- [ ] 以下五个主题 key 已注册，且每个 key 只出现一次：
  - `tangerineui`
  - `tangerineui-purple`
  - `tangerineui-cherry`
  - `tangerineui-lagoon`
  - `tangerineui-granite`
- [ ] 对应的 SCSS 入口文件存在。

### 本地化

以下文件必须包含所有已注册主题的名称：

- [ ] `config/locales/en.yml`
- [ ] `config/locales/fi.yml`
- [ ] `config/locales/zh-CN.yml`
- [ ] `config/locales/zh-TW.yml`
- [ ] `config/locales/zh-HK.yml`
- [ ] `config/locales/ja.yml`

新增本地化内容必须使用 `add_locale_translation`。检查 Tangerine Granite 的名称：中文为“岩灰”，日文为“グラナイト”。

## 构建前验证

在项目根目录运行：

```bash
bash -n build-config.sh setup.sh patch.sh themes/*.sh
git diff --check
```

确认补丁结果：

```bash
grep -F 'MAX_CHARS = 2600' mastodon_source/app/validators/status_length_validator.rb
grep -F 'IMAGE_LIMIT = 48' mastodon_source/app/models/media_attachment.rb
grep -F 'MAX_OPTIONS      = 8' mastodon_source/app/validators/poll_options_validator.rb
```

确认 Dockerfile 中包含配置生成的元数据和镜像仓库：

```bash
. ./build-config.sh
grep -F "ARG MASTODON_VERSION_METADATA=\"${CUSTOM_BUILD_METADATA}\"" mastodon_source/Dockerfile
grep -F "ENV GITHUB_REPOSITORY=\"${DOCKER_IMAGE_REPOSITORY}\"" mastodon_source/Dockerfile
```

## 构建和发布检查表

- [ ] `bash ./setup.sh` 成功完成。
- [ ] Mastodon 的三个限制补丁均已应用。
- [ ] Dockerfile 的版本元数据和镜像仓库正确。
- [ ] `config/themes.yml` 中没有重复主题注册。
- [ ] 八个主题名称在六个语言文件中均已注入。
- [ ] 主题入口文件和依赖文件均存在。
- [ ] Bash 语法检查通过。
- [ ] `git diff --check` 通过。
- [ ] 主服务镜像构建成功。
- [ ] Streaming 镜像构建成功。
- [ ] 使用 `build-config.sh` 中生成的 tag 检查两个镜像。
- [ ] 发布前保留构建日志和最终配置变更记录。

镜像构建命令如下：

```bash
cd mastodon_source
. ../build-config.sh
docker build --tag "${DOCKER_IMAGE_REPOSITORY}:${BUILD_IMAGE_TAG}" .
docker build --tag "${DOCKER_STREAMING_IMAGE_REPOSITORY}:${BUILD_IMAGE_TAG}" -f ./streaming/Dockerfile .
```

如果任一补丁或主题步骤失败，应先查看失败文件的实际内容，再调整脚本锚点或主题兼容性。不要跳过失败步骤继续构建。
