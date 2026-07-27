# Agent Development & Customization Guide (AGENTS.md)

This document is designed for AI code agents (like future developer assistants) to understand the project architecture, engineering guidelines, parameters, and design preferences.

---

## 1. Project Overview & Architecture

This repository manages a patching and customization pipeline for building custom Mastodon Docker images.
*   **Target Mastodon Version**: configured in `build-config.sh`
*   **Custom Build Metadata suffix**: configured in `build-config.sh`
*   **Docker Registry Repo**: configured in `build-config.sh`

### File Map
*   **setup.sh** (project root): Entrance script. Performs clean-room setup (deletes previous outputs/clones, prepares `tmp/`), clones official Mastodon repository at the specified branch/tag, and delegates to `patch.sh`.
*   **patch.sh** (project root): Controls core parameter modifications and executes theme hooks in `themes/`.
*   **build-config.sh** (project root): Single source of truth for Mastodon, theme, image, and build metadata versions.
*   **themes/utils.sh**: Central utility script housing portable shell helper functions (safe replacement, idempotent theme registration, and smart locale injection).
*   **themes/bird-ui.sh**: Integrates Mastodon Bird UI theme (with variants: Auto, Accessible, Accessible Plus).
*   **themes/tangerine-ui.sh**: Integrates Tangerine Neue theme (with variants: Default, Purple, Cherry, Lagoon, Granite/岩灰).

---

## 2. Core Coding Rules & Project Preferences

Future agents working on this repository must strictly adhere to these rules:

### A. Zero External Dependencies in Scripting
*   **Rule**: Never introduce Node.js, Python, or Ruby dependencies within the setup/patch pipeline.
*   **Rationale**: The build agent (e.g. minimal runner, Docker build daemon) may not have these runtimes installed.
*   **Solution**: Rely exclusively on POSIX standard tools like `bash`, `awk`, and `grep`.

### B. Avoid Raw `sed` (No Silent Failures)
*   **Rule**: Never write raw `sed -i` commands. Use `safe_replace` (defined in `patch.sh` and `themes/utils.sh`).
*   **Rationale**: Raw `sed` fails silently if the match pattern changes in upstream Mastodon releases. This leads to broken builds going unnoticed.
*   **Implementation**: `safe_replace` checks if the search pattern exists. If it doesn't, it checks if the replacement has already been applied (idempotence check for local dry-runs). If neither matches, it prints a diagnostic error and terminates the script (`exit 1`) to fail the build immediately.

### C. Pure POSIX `awk` String Replacements
*   **Rule**: Perform all replacements using `awk` substring substitution instead of regex.
*   **Rationale**: Avoids escape character bugs (e.g. escaping newlines, slashes, pipes) and ensures GNU/BSD/BusyBox compatibility.
*   **Helper Signature**: `safe_replace <literal_search_string> <literal_replacement_string> <file_path>`

### D. Smart Locales Injection
*   **Rule**: Localized translations must be injected using `add_locale_translation` helper.
*   **Rationale**: In Mastodon 4.6.0+, theme locale keys under `themes:` are optional. If a locale file (like `zh-HK.yml`) lacks the `themes:` block, raw appends will fail.
*   **Solution**: The helper dynamically checks for `  themes:` (indented by 2 spaces). If missing, it locates the top-level locale key (e.g. `zh-HK:`) and initializes the block before adding the keys.

---

## 3. Specifications of Custom Patches

When upgrading Mastodon versions, verify that these specific constants and lines are successfully patched:

| Custom Patch Goal | Target File | Search Pattern | Replacement Pattern |
|---|---|---|---|
| **Max Post Character Limit** | `app/validators/status_length_validator.rb` | `MAX_CHARS = 500` | `MAX_CHARS = 2600` |
| **Max Upload Image Limit** | `app/models/media_attachment.rb` | `IMAGE_LIMIT = 16` | `IMAGE_LIMIT = 48` |
| **Max Poll Options Limit** | `app/validators/poll_options_validator.rb` | `MAX_OPTIONS      = 4` | `MAX_OPTIONS      = 8` |
| **Version metadata** | `Dockerfile` | `ARG MASTODON_VERSION_METADATA=""` | Generated from `CUSTOM_BUILD_METADATA` and `DOCKER_IMAGE_REPOSITORY` in `build-config.sh` |

---

## 4. Theme & Localisation Matrix

All themes must support and translate correctly across five locales: English (`en`), Finnish (`fi`), Simplified Chinese (`zh-CN`), Traditional Chinese (`zh-TW`), Hong Kong Chinese (`zh-HK`), and Japanese (`ja`).

### Localisation Registry Preference
*   **Tangerine Granite Variant**: Translates as **`岩灰`** in all Chinese locales (`zh-CN`, `zh-TW`, `zh-HK`) and **`グラナイト`** in Japanese (`ja`).
