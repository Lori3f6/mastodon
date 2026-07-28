#!/usr/bin/env bash

set -e

PROJECT_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
. "$PROJECT_ROOT/build-config.sh"

cd "$PROJECT_ROOT"

echo "Removing generated directories..."
rm -rf "$PROJECT_ROOT/mastodon_source"
rm -rf "$PROJECT_ROOT/tmp"
mkdir -p "$PROJECT_ROOT/tmp"
echo "Cloning Mastodon ${MASTODON_TAG}..."
git clone -b "$MASTODON_TAG" --single-branch --depth=1 https://github.com/mastodon/mastodon.git "$PROJECT_ROOT/mastodon_source"
echo "Applying patches and themes..."
bash "$PROJECT_ROOT/patch.sh"
echo "Source setup complete."
