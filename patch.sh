#!/usr/bin/env bash

set -e

PROJECT_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
. "$PROJECT_ROOT/build-config.sh"

MASTODON_FOLDER="$PROJECT_ROOT/mastodon_source"

# Helper function to perform safe replacement
# Usage: safe_replace <search> <replace> <file>
safe_replace() {
  local search="$1"
  local replace="$2"
  local file="$3"

  if [ ! -f "$file" ]; then
    echo "Error: File $file does not exist!" >&2
    exit 1
  fi

  # Check if the search pattern exists in the file
  if ! grep -qF "$search" "$file"; then
    # If the search pattern doesn't exist, check if it has already been replaced
    if grep -qF "$replace" "$file"; then
      echo "Info: '$search' already replaced with '$replace' in $file"
      return 0
    else
      echo "Error: Target pattern '$search' not found in $file!" >&2
      exit 1
    fi
  fi

  # Execute the replacement using portable awk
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

# ref: https://github.com/wxwmoe/mastodon
# content length limit 500 -> 2600:
safe_replace "MAX_CHARS = 500" "MAX_CHARS = 2600" "$MASTODON_FOLDER/app/validators/status_length_validator.rb"

# Frontend character check will read the value defined in mastodon/app/serializers/rest/instance_serializer.rb
# which will read value from validators (for example status_length_validator) 
# please see the references below:
# ref1: https://github.com/mastodon/mastodon/pull/28928
# ref2: https://github.com/mastodon/mastodon/pull/30091
# So these frontend patch are not needed now.
# sed -i "s|length(fulltext) > 500|length(fulltext) > 2600|" mastodon_source/app/javascript/mastodon/features/compose/components/compose_form.jsx
# sed -i "s|CharacterCounter max={500}|CharacterCounter max={2600}|" mastodon_source/app/javascript/mastodon/features/compose/components/compose_form.jsx

# For attachment resizing, it has been removed from client side.
# Mastodon v4.2.0 has changed the media size limit to a relatively adequate limit as:
#   - pixels 2_073_600 (1920x1080px) -> 8_294_400 (3840x2160px)
#   - IMAGE_LIMIT 10 -> 16 MB
#   - VIDEO_LIMIT 40 -> 99 MB
# So it may not need a patch.
# ref: https://github.com/mastodon/mastodon/commit/9bda93374093c738f1007922b2e8df58043c718f (#23726)

# Edit 2024/12/15: we may still need to increase the limitation for image uploading
safe_replace "IMAGE_LIMIT = 16" "IMAGE_LIMIT = 48" "$MASTODON_FOLDER/app/models/media_attachment.rb"

# Poll options limit 4 -> 8:
# the same as the max chars:
# ref: https://github.com/mastodon/mastodon/pull/29490
# sed -i "s|options.size >= 4|options.size >= 8|" mastodon_source/app/javascript/mastodon/features/compose/components/poll_form.jsx

safe_replace "MAX_OPTIONS      = 4" "MAX_OPTIONS      = 8" "$MASTODON_FOLDER/app/validators/poll_options_validator.rb"

# Dockerfile adjustments
dockerfile_metadata="ARG MASTODON_VERSION_METADATA=\"${CUSTOM_BUILD_METADATA}\"
ENV GITHUB_REPOSITORY=\"${DOCKER_IMAGE_REPOSITORY}\""
safe_replace 'ARG MASTODON_VERSION_METADATA=""' "$dockerfile_metadata" "$MASTODON_FOLDER/Dockerfile"

# Apply themes
for f in "$PROJECT_ROOT"/themes/*.sh; do
  bash "$f"
done
