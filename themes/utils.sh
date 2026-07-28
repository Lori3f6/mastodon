#!/usr/bin/env bash

# Shared functions for theme setup scripts.

THEMES_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PROJECT_ROOT="$(CDPATH= cd -- "$THEMES_DIR/.." && pwd)"
. "$PROJECT_ROOT/build-config.sh"

# Download a file and verify that it is not empty.
# Usage: download_file <url> <dest_path>
download_file() {
  local url="$1"
  local dest="$2"

  echo "Downloading $url to $dest..."
  mkdir -p "$(dirname "$dest")"
  
  if ! wget -q "$url" -O "$dest"; then
    echo "Error: Failed to download $url" >&2
    exit 1
  fi

  if [ ! -s "$dest" ]; then
    echo "Error: Downloaded file $dest is empty!" >&2
    exit 1
  fi
}

# Replace one literal string in a file and fail if the target is absent.
# Usage: safe_replace <search> <replace> <file>
safe_replace() {
  local search="$1"
  local replace="$2"
  local file="$3"

  if [ ! -f "$file" ]; then
    echo "Error: File $file does not exist!" >&2
    exit 1
  fi

  if ! grep -qF "$search" "$file"; then
    if grep -qF "$replace" "$file"; then
      echo "Info: '$search' already replaced with '$replace' in $file"
      return 0
    else
      echo "Error: Target pattern '$search' not found in $file!" >&2
      exit 1
    fi
  fi

  # Use Awk substring functions instead of regular-expression replacement.
  local file_tmp="${file}.tmp"
  if ! awk -v search="$search" -v replace="$replace" '
    {
      pos = index($0, search)
      if (pos > 0) {
        print substr($0, 1, pos - 1) replace substr($0, pos + length(search))
      } else {
        print
      }
    }
  ' "$file" > "$file_tmp"; then
    echo "Error: Failed to replace '$search' in $file using awk" >&2
    rm -f "$file_tmp"
    exit 1
  fi

  mv "$file_tmp" "$file"
  echo "Success: Replaced '$search' with '$replace' in $file"
}

# Register a theme in themes.yml if it is not already present.
# Usage: register_theme <theme_key> <theme_path> <themes_yml_file>
register_theme() {
  local key="$1"
  local path="$2"
  local file="$3"

  if [ ! -f "$file" ]; then
    echo "Error: Theme config file $file does not exist!" >&2
    exit 1
  fi

  if grep -q "^${key}:" "$file"; then
    echo "Info: Theme '$key' is already registered in $file"
  else
    echo "${key}: ${path}" >> "$file"
    echo "Success: Registered theme '$key' in $file"
  fi
}

# Add locale translations under an existing or newly created themes: block.
# Usage: add_locale_translation <file> <check_key> <lines_to_insert>
add_locale_translation() {
  local file="$1"
  local check_key="$2"
  local insert_text="$3"

  if [ ! -f "$file" ]; then
    echo "Error: Locale file $file does not exist!" >&2
    exit 1
  fi

  # Check if key is already present
  if grep -qF "$check_key:" "$file"; then
    echo "Info: Locale key '$check_key' already exists in $file"
    return 0
  fi

  local file_tmp="${file}.tmp"

  # Check if themes: block exists
  if grep -q "^  themes:" "$file"; then
    # themes: block exists, insert after it
    if ! awk -v anchor="  themes:" -v text="$insert_text" '
      $0 == anchor { print; print text; next }
      { print }
    ' "$file" > "$file_tmp"; then
      echo "Error: Failed to insert translation key '$check_key' into $file using awk" >&2
      rm -f "$file_tmp"
      exit 1
    fi
  else
    # themes: block does not exist, insert under top-level locale root (e.g. "zh-HK:")
    if ! awk -v text="$insert_text" '
      !inserted && /^[a-zA-Z0-9_-]+:$/ {
        print
        print "  themes:"
        print text
        inserted = 1
        next
      }
      { print }
    ' "$file" > "$file_tmp"; then
      echo "Error: Failed to insert translation block '$check_key' into $file using awk" >&2
      rm -f "$file_tmp"
      exit 1
    fi
  fi

  mv "$file_tmp" "$file"
  echo "Success: Added translation for '$check_key' to $file"
}
