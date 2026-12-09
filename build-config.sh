#!/usr/bin/env bash

# Shared source, theme, image, and build metadata settings.
# Keep this file limited to shell-compatible variable assignments.

MASTODON_VERSION="5.0.0"
MASTODON_TAG="v${MASTODON_VERSION}"

BIRD_UI_VERSION="5.0.0-2026-12-02"
# https://github.com/rollecode/mastodon-bird-ui
TANGERINE_UI_VERSION="3.0.0"
# now moved to Tangerine-Neue UI
# https://github.com/mattbirchler/Tangerine-Neue-for-Mastodon

CUSTOM_BUILD_METADATA="yai"
DOCKER_IMAGE_REPOSITORY="lori3f6/mastodon"
DOCKER_STREAMING_IMAGE_REPOSITORY="${DOCKER_IMAGE_REPOSITORY}-streaming"
BUILD_IMAGE_TAG="${MASTODON_TAG}-${CUSTOM_BUILD_METADATA}"
