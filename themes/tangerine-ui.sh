#!/bin/bash
# Integrate Tangerine Neue.
# The original repository is no longer maintained; this project uses its fork:
# https://github.com/mattbirchler/Tangerine-Neue-for-Mastodon

# Load shared functions and build configuration.
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
. "$SCRIPT_DIR/utils.sh"

echo "Integrating Tangerine Neue..."

repo_folder="$PROJECT_ROOT/tmp/tangerine-ui"
mastodon_folder="$PROJECT_ROOT/mastodon_source"

# Fetch the repository before checking out the configured tag.
rm -rf "$repo_folder"
if ! git clone -b main https://github.com/mattbirchler/Tangerine-Neue-for-Mastodon.git "$repo_folder"; then
  echo "Error: Failed to clone Tangerine UI!" >&2
  exit 1
fi

if ! (cd "$repo_folder" && git checkout "$TANGERINE_UI_VERSION"); then
  echo "Error: Failed to select Tangerine UI tag $TANGERINE_UI_VERSION!" >&2
  exit 1
fi

# Copy the styles into the Mastodon source tree.
if ! cp -rv "$repo_folder"/mastodon/app/javascript/styles/* "$mastodon_folder"/app/javascript/styles; then
  echo "Error: Failed to copy Tangerine UI styles!" >&2
  exit 1
fi

# Register the theme entry points.
THEMES_CONFIG="$mastodon_folder/config/themes.yml"
register_theme "tangerineui" "styles/tangerineui.scss" "$THEMES_CONFIG"
register_theme "tangerineui-purple" "styles/tangerineui-purple.scss" "$THEMES_CONFIG"
register_theme "tangerineui-cherry" "styles/tangerineui-cherry.scss" "$THEMES_CONFIG"
register_theme "tangerineui-lagoon" "styles/tangerineui-lagoon.scss" "$THEMES_CONFIG"
register_theme "tangerineui-granite" "styles/tangerineui-granite.scss" "$THEMES_CONFIG"

# Add localized theme names.
LOCALES_DIR="$mastodon_folder/config/locales"

add_locale_translation "$LOCALES_DIR/en.yml" "tangerineui" "    tangerineui: Tangerine UI
    tangerineui-purple: Tangerine UI (Purple)
    tangerineui-cherry: Tangerine UI (Cherry)
    tangerineui-lagoon: Tangerine UI (Lagoon)
    tangerineui-granite: Tangerine UI (Granite)"

add_locale_translation "$LOCALES_DIR/fi.yml" "tangerineui" "    tangerineui: Tangerine UI
    tangerineui-purple: Tangerine UI (violetti)
    tangerineui-cherry: Tangerine UI (kirsikka)
    tangerineui-lagoon: Tangerine UI (laguuni)
    tangerineui-granite: Tangerine UI (graniitti)"

add_locale_translation "$LOCALES_DIR/zh-CN.yml" "tangerineui" "    tangerineui: Tangerine UI
    tangerineui-purple: Tangerine UI（紫）
    tangerineui-cherry: Tangerine UI（樱）
    tangerineui-lagoon: Tangerine UI（礁湖）
    tangerineui-granite: Tangerine UI（岩灰）"

add_locale_translation "$LOCALES_DIR/zh-TW.yml" "tangerineui" "    tangerineui: Tangerine UI
    tangerineui-purple: Tangerine UI（紫）
    tangerineui-cherry: Tangerine UI（櫻）
    tangerineui-lagoon: Tangerine UI（礁湖）
    tangerineui-granite: Tangerine UI（岩灰）"

add_locale_translation "$LOCALES_DIR/zh-HK.yml" "tangerineui" "    tangerineui: Tangerine UI
    tangerineui-purple: Tangerine UI（紫）
    tangerineui-cherry: Tangerine UI（櫻）
    tangerineui-lagoon: Tangerine UI（礁湖）
    tangerineui-granite: Tangerine UI（岩灰）"

add_locale_translation "$LOCALES_DIR/ja.yml" "tangerineui" "    tangerineui: Tangerine UI
    tangerineui-purple: Tangerine UI (パープル)
    tangerineui-cherry: Tangerine UI (チェリー)
    tangerineui-lagoon: Tangerine UI (ラグーン)
    tangerineui-granite: Tangerine UI (グラナイト)"
