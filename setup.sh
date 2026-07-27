#!/usr/bin/env bash

set -e

PROJECT_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
. "$PROJECT_ROOT/build-config.sh"

cd "$PROJECT_ROOT"

echo "Cleaning up..."
rm -rf "$PROJECT_ROOT/mastodon_source"
rm -rf "$PROJECT_ROOT/tmp"
mkdir -p "$PROJECT_ROOT/tmp"
echo "Fetching the mastodon source online..."
git clone -b "$MASTODON_TAG" --single-branch --depth=1 https://github.com/mastodon/mastodon.git "$PROJECT_ROOT/mastodon_source"
echo "Patching mastodon source..."
bash "$PROJECT_ROOT/patch.sh"
echo "Setup done!"
