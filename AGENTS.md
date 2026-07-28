# 项目开发指南

本文说明项目结构、脚本约束和版本更新时必须保持的行为。

## 项目结构

本项目从 Mastodon 源码生成自定义 Docker 镜像。版本和镜像配置集中在 `build-config.sh`。

| 文件 | 作用 |
|---|---|
| `setup.sh` | 清理生成目录，克隆指定 Mastodon tag，并调用 `patch.sh`。 |
| `patch.sh` | 修改 Mastodon 后端限制、写入 Dockerfile 元数据，并执行主题脚本。 |
| `build-config.sh` | 定义 Mastodon、主题、镜像和构建元数据。 |
| `themes/utils.sh` | 提供安全替换、主题注册和本地化注入函数。 |
| `themes/bird-ui.sh` | 集成 Bird UI 的三个主题入口。 |
| `themes/tangerine-ui.sh` | 集成 Tangerine Neue 的五个主题入口。 |
| `VERSION_UPGRADE.md` | 提供版本更新流程和检查表。 |

`mastodon_source/` 和 `tmp/` 是脚本生成的目录，不应直接修改。

## 脚本约束

### 运行时依赖

脚本不能引入 Node.js、Python 或 Ruby 作为额外运行时。文本处理使用 Bash、Awk、grep 等已有工具，源码和主题下载使用项目已有的命令。

### 字面量替换

所有文件替换都必须使用项目中的 `safe_replace`：

```bash
safe_replace <literal_search_string> <literal_replacement_string> <file_path>
```

不要使用原始 `sed -i`。`safe_replace` 必须：

1. 检查目标文件存在。
2. 用字面量搜索确认原始文本存在。
3. 在原始文本不存在但替换文本已存在时返回成功，以支持重复执行。
4. 在两者都不存在时终止脚本。
5. 使用 Awk 的 `index`、`substr` 和 `length` 完成替换。

### 本地化注入

主题名称必须通过 `add_locale_translation` 注入。该函数需要支持两种 locale 文件：

- 已有缩进为两个空格的 `themes:` 块。
- 没有 `themes:` 块，只有顶层 locale key 的文件。

函数必须检查重复 key，避免重复写入。

## 自定义补丁

升级 Mastodon 后，确认以下锚点和目标值仍适用于目标版本：

| 目的 | 文件 | 原始锚点 | 目标值 |
|---|---|---|---|
| 帖子长度 | `app/validators/status_length_validator.rb` | `MAX_CHARS = 500` | `MAX_CHARS = 2600` |
| 图片上传大小 | `app/models/media_attachment.rb` | `IMAGE_LIMIT = 16` | `IMAGE_LIMIT = 48` |
| 投票选项数量 | `app/validators/poll_options_validator.rb` | `MAX_OPTIONS      = 4` | `MAX_OPTIONS      = 8` |
| Docker 构建元数据 | `Dockerfile` | `ARG MASTODON_VERSION_METADATA=""` | 由 `CUSTOM_BUILD_METADATA` 和 `DOCKER_IMAGE_REPOSITORY` 生成 |

如果上游源码改变了锚点，先检查目标文件，再修改 `patch.sh`。不要修改生成目录来绕过失败。

## 主题和语言

主题脚本必须注册以下入口：

- Bird UI：Auto、Accessible、Accessible Plus。
- Tangerine Neue：Default、Purple、Cherry、Lagoon、Granite。

所有主题名称都要注入以下六个语言文件：

`en.yml`、`fi.yml`、`zh-CN.yml`、`zh-TW.yml`、`zh-HK.yml`、`ja.yml`。

Tangerine Granite 在三个中文语言文件中使用“岩灰”，在日文文件中使用“グラナイト”。

## 版本更新

1. 在 `build-config.sh` 修改版本变量。
2. 使用 `bash ./setup.sh` 重新生成源码。
3. 检查补丁锚点、主题入口和本地化 key。
4. 运行 Bash 语法检查、差异检查和 Docker 构建。

详细步骤见 [VERSION_UPGRADE.md](VERSION_UPGRADE.md)。
