#!/bin/bash
# Integrate Mastodon Bird UI.
# Source: https://github.com/ronilaukkarinen/mastodon-bird-ui

# Load shared functions and build configuration.
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
. "$SCRIPT_DIR/utils.sh"

echo "Integrating Bird UI..."

repo_folder="$PROJECT_ROOT/tmp/mastodon-bird-ui"
mastodon_folder="$PROJECT_ROOT/mastodon_source"
styles_dir="$mastodon_folder/app/javascript/styles"
bird_ui_dir="$styles_dir/mastodon-bird-ui"

# Fetch the repository before checking out the configured tag.
rm -rf "$repo_folder"
if ! git clone -b main https://github.com/ronilaukkarinen/mastodon-bird-ui.git "$repo_folder"; then
  echo "Error: Failed to clone Mastodon Bird UI!" >&2
  exit 1
fi

if ! (cd "$repo_folder" && git checkout "$BIRD_UI_VERSION"); then
  echo "Error: Failed to select Bird UI tag $BIRD_UI_VERSION!" >&2
  exit 1
fi

# Copy the styles into the Mastodon source tree.
mkdir -p "$bird_ui_dir"
if ! cp -rv "$repo_folder"/src/* "$bird_ui_dir"/; then
  echo "Error: Failed to copy Bird UI styles!" >&2
  exit 1
fi

# Create the module entry point expected by the theme imports.
cat > "$bird_ui_dir/mastodon-bird-ui.scss" << 'EOF'
@use "index";
EOF

# Create the three theme entry points.
cat > "$styles_dir/mastodon-bird-ui-auto.scss" << 'EOF'
@use 'application';
@use 'mastodon-bird-ui';
@use 'mastodon-bird-ui/variables/light-mixin' as light;

[data-color-scheme="light"] {
  @include light.tokens;
}

@media (prefers-color-scheme: light) {
  html:not([data-color-scheme]) {
    @include light.tokens;
  }
}
EOF

cat > "$styles_dir/mastodon-bird-ui-accessible.scss" << 'EOF'
@use 'application';
@use 'mastodon-bird-ui';
@use 'mastodon-bird-ui/variants/accessible';
EOF

cat > "$styles_dir/mastodon-bird-ui-accessible-plus.scss" << 'EOF'
@use 'application';
@use 'mastodon-bird-ui';
@use 'mastodon-bird-ui/variants/accessible-plus';
EOF

# Register the theme entry points.
THEMES_CONFIG="$mastodon_folder/config/themes.yml"
register_theme "mastodon-bird-ui-auto" "styles/mastodon-bird-ui-auto.scss" "$THEMES_CONFIG"
register_theme "mastodon-bird-ui-accessible" "styles/mastodon-bird-ui-accessible.scss" "$THEMES_CONFIG"
register_theme "mastodon-bird-ui-accessible-plus" "styles/mastodon-bird-ui-accessible-plus.scss" "$THEMES_CONFIG"

# Add localized theme names.
LOCALES_DIR="$mastodon_folder/config/locales"

add_locale_translation "$LOCALES_DIR/en.yml" "mastodon-bird-ui-auto" "    mastodon-bird-ui-auto: Mastodon Bird UI
    mastodon-bird-ui-accessible: Mastodon Bird UI (Accessible)
    mastodon-bird-ui-accessible-plus: Mastodon Bird UI (Accessible Plus)"

add_locale_translation "$LOCALES_DIR/fi.yml" "mastodon-bird-ui-auto" "    mastodon-bird-ui-auto: Mastodon Bird UI
    mastodon-bird-ui-accessible: Mastodon Bird UI (saavutettava)
    mastodon-bird-ui-accessible-plus: Mastodon Bird UI (saavutettava Plus)"

add_locale_translation "$LOCALES_DIR/zh-CN.yml" "mastodon-bird-ui-auto" "    mastodon-bird-ui-auto: Mastodon Bird UI
    mastodon-bird-ui-accessible: Mastodon Bird UI（无障碍）
    mastodon-bird-ui-accessible-plus: Mastodon Bird UI（无障碍强化版）"

add_locale_translation "$LOCALES_DIR/zh-TW.yml" "mastodon-bird-ui-auto" "    mastodon-bird-ui-auto: Mastodon Bird UI
    mastodon-bird-ui-accessible: Mastodon Bird UI（無障礙）
    mastodon-bird-ui-accessible-plus: Mastodon Bird UI（無障礙強化版）"

add_locale_translation "$LOCALES_DIR/zh-HK.yml" "mastodon-bird-ui-auto" "    mastodon-bird-ui-auto: Mastodon Bird UI
    mastodon-bird-ui-accessible: Mastodon Bird UI（無障礙）
    mastodon-bird-ui-accessible-plus: Mastodon Bird UI（無障礙強化版）"

add_locale_translation "$LOCALES_DIR/ja.yml" "mastodon-bird-ui-auto" "    mastodon-bird-ui-auto: Mastodon Bird UI
    mastodon-bird-ui-accessible: Mastodon Bird UI (アクセシブル)
    mastodon-bird-ui-accessible-plus: Mastodon Bird UI (アクセシブル プラス)"
