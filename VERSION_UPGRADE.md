# 版本升级备忘录

本文记录本项目升级 Mastodon 及主题版本时需要同步检查的内容。当前项目的源码目录和临时目录由脚本动态生成，不属于 Git 跟踪文件；版本升级只应修改 `build-config.sh` 和必要的补丁锚点，不应直接修改 `mastodon_source/` 中生成的文件。

## 当前版本信息

版本的唯一来源是 `build-config.sh`，升级前应先查看该文件：

| 项目 | 当前实际或脚本值 | 所在位置 | 说明 |
|---|---|---|---|
| Mastodon 源码 | `MASTODON_TAG` | `build-config.sh` | `setup.sh` 使用该 tag 克隆源码 |
| 镜像标签 | `BUILD_IMAGE_TAG` | `build-config.sh` | 由 Mastodon tag 和构建后缀组合 |
| 自定义构建后缀 | `CUSTOM_BUILD_METADATA` | `build-config.sh` | 写入生成的 Dockerfile |
| Bird UI | `BIRD_UI_VERSION` | `build-config.sh` | 主题固定版本，不随 Mastodon 自动变化 |
| Tangerine Neue | `TANGERINE_UI_VERSION` | `build-config.sh` | 主题固定版本，不随 Mastodon 自动变化 |
| Docker 仓库 | `DOCKER_IMAGE_REPOSITORY` | `build-config.sh` | 写入生成的 Dockerfile |

## 目前升级时需要修改的位置

### 只升级 Mastodon

1. 修改 `build-config.sh` 中的 `MASTODON_VERSION`；`MASTODON_TAG` 和 `BUILD_IMAGE_TAG` 会自动更新。
2. 执行 `setup.sh`，让脚本重新生成 `mastodon_source/`。
3. 检查 `patch.sh` 中的所有补丁目标。上游变更后，以下内容可能发生变化：
   - `MAX_CHARS = 500`
   - `IMAGE_LIMIT = 16`
   - `MAX_OPTIONS      = 4`
   - `ARG MASTODON_VERSION_METADATA=""`
4. 检查主题脚本生成的入口文件、`config/themes.yml` 和六个语言文件。
5. 确认生成的源码中补丁值为 2600 字符、48 MB、8 个投票选项，并确认 Dockerfile 中包含自定义元数据。

### 同时升级主题

Mastodon 版本和主题版本是相互独立的。只有确实要升级主题时，才修改：

- `build-config.sh` 中的 `BIRD_UI_VERSION` 或 `TANGERINE_UI_VERSION`；
- 必要时重新检查主题上游的目录结构、入口 SCSS 文件和主题名称。

## 推荐的集中配置方案

`build-config.sh` 是只包含 shell 变量的配置文件，实际内容以该文件为准：

```sh
# 版本字段集中定义在 build-config.sh 中，不要在其他文件复制具体值。
. ./build-config.sh
```

之后只在这个文件修改版本：

- `setup.sh` source 该文件，并使用 `${MASTODON_TAG}` 克隆源码；
- `patch.sh` 使用 `${CUSTOM_BUILD_METADATA}` 和 `${DOCKER_IMAGE_REPOSITORY}` 生成 Dockerfile 补丁；
- 两个主题脚本分别使用 `${BIRD_UI_VERSION}` 和 `${TANGERINE_UI_VERSION}` checkout；
- `readme.md` 的构建命令改为先 source 配置，再用变量生成镜像标签；
- `AGENTS.md` 改为说明“版本以 `build-config.sh` 为准”，避免再次维护固定版本号。

集中配置文件必须保持为 shell 可 source 的纯配置文件，不要放入 JSON、YAML 或需要 Node.js、Python、Ruby 解析的格式，以符合本项目的零外部运行时依赖要求。

## 需要配套的脚本调整

集中配置不能只新增变量，还需要统一脚本的加载方式：

1. 每个脚本使用稳定的项目根目录路径加载 `build-config.sh`，避免从其他工作目录执行时找不到配置。
2. `patch.sh` 使用 Bash 执行，以支持其中的 `local` 语法。
3. `safe_replace` 的搜索字符串仍保留在 `patch.sh` 中，因为它们是针对上游源码结构的补丁锚点，不属于版本配置。
4. 主题版本升级后仍需重新执行主题脚本；不能因为版本集中管理，就假设主题资源与旧版本兼容。

## 推荐的升级流程

```text
确定目标版本
    ↓
只修改 build-config.sh
    ↓
重新克隆 Mastodon 源码
    ↓
检查 safe_replace 的上游锚点
    ↓
执行主题集成与本地化注入
    ↓
检查生成文件、版本元数据和镜像标签
    ↓
执行语法检查、差异检查和实际 Docker 构建
```

## 升级完成检查表

- [x] `build-config.sh` 中的 Mastodon 版本、主题版本和构建后缀已确认。
- [x] `setup.sh` 使用配置中的 Mastodon tag，并成功完成源码及主题下载。
- [x] `patch.sh` 的三个限制补丁均成功执行。
- [x] 生成的 Dockerfile 包含 `CUSTOM_BUILD_METADATA` 对应的值和仓库地址。
- [x] `config/themes.yml` 中的主题入口没有重复注册。
- [x] `en`、`fi`、`zh-CN`、`zh-TW`、`zh-HK`、`ja` 六个语言文件包含所有主题名称。
- [x] Tangerine Granite 在已注入的中文语言中为“岩灰”，日文为“グラナイト”。
- [x] `bash -n` 和 `git diff --check` 通过。
- [ ] Docker 镜像构建尚未执行。
- [x] `readme.md`、`AGENTS.md` 与配置文件中的版本说明改为引用统一配置。

## 结论

集中配置已经实施，能够消除当前最容易遗漏的 Mastodon 版本、镜像标签和主题 tag 不一致问题。本次 setup 和六种语言的主题注入均已成功完成；Docker 镜像构建仍需单独执行。下一次升级时优先修改 `build-config.sh`，然后按本备忘录检查上游补丁锚点和主题兼容性。
