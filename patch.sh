#!/usr/bin/env bash

set -e

PROJECT_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
. "$PROJECT_ROOT/build-config.sh"

MASTODON_FOLDER="$PROJECT_ROOT/mastodon_source"

# Replace one literal string and fail if the target is absent.
# Usage: safe_replace <literal_search> <literal_replacement> <file>
safe_replace() {
  local search="$1"
  local replace="$2"
  local file="$3"

  if [ ! -f "$file" ]; then
    echo "Error: File $file does not exist!" >&2
    exit 1
  fi

  # Accept an already applied replacement so the script remains idempotent.
  if ! grep -qF "$search" "$file"; then
    if grep -qF "$replace" "$file"; then
      echo "Info: '$search' already replaced with '$replace' in $file"
      return 0
    else
      echo "Error: Target pattern '$search' not found in $file!" >&2
      exit 1
    fi
  fi

  # Use Awk substring functions for a literal replacement.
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
  echo "Success: Patched $file"
}

# Increase the post length limit.
safe_replace "MAX_CHARS = 500" "MAX_CHARS = 2600" "$MASTODON_FOLDER/app/validators/status_length_validator.rb"

# Increase the image upload limit.
safe_replace "IMAGE_LIMIT = 16" "IMAGE_LIMIT = 48" "$MASTODON_FOLDER/app/models/media_attachment.rb"

# Increase the poll option limit.
safe_replace "MAX_OPTIONS      = 4" "MAX_OPTIONS      = 8" "$MASTODON_FOLDER/app/validators/poll_options_validator.rb"

# Add build metadata to the Dockerfile.
dockerfile_metadata="ARG MASTODON_VERSION_METADATA=\"${CUSTOM_BUILD_METADATA}\"
ENV GITHUB_REPOSITORY=\"${DOCKER_IMAGE_REPOSITORY}\""
safe_replace 'ARG MASTODON_VERSION_METADATA=""' "$dockerfile_metadata" "$MASTODON_FOLDER/Dockerfile"

# Run each theme integration script.
for f in "$PROJECT_ROOT"/themes/*.sh; do
  bash "$f"
done
