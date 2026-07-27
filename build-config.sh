#!/usr/bin/env bash

# Single source of truth for source, theme, and image versions.
# Keep this file limited to shell-compatible variable assignments so it can be
# sourced by every build script without external runtimes.

MASTODON_VERSION="4.6.4"
MASTODON_TAG="v${MASTODON_VERSION}"

BIRD_UI_VERSION="4.0.0"
TANGERINE_UI_VERSION="2.6.5"

CUSTOM_BUILD_METADATA="yai"
DOCKER_IMAGE_REPOSITORY="lori3f6/mastodon"
DOCKER_STREAMING_IMAGE_REPOSITORY="${DOCKER_IMAGE_REPOSITORY}-streaming"
BUILD_IMAGE_TAG="${MASTODON_TAG}-${CUSTOM_BUILD_METADATA}"
