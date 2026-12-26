#!/usr/bin/env bash
# Recreate the installed navigation plugin and its machine-local registry.
# Called by ~/.config/yadm/git-hooks/after-update; can also be run manually with bash.
set -euo pipefail

for dependency in herdr jq; do
    if ! command -v "$dependency" >/dev/null 2>&1; then
        printf 'Herdr plugin restore skipped: %s is not installed.\n' "$dependency" >&2
        exit 0
    fi
done

revision=79679dacc791f70fc34de8b29a3cf9706c0f5b2f
plugins=$(herdr plugin list --json)
plugin_root=$(jq -r --arg revision "$revision" '
    .result.plugins[]
    | select(.plugin_id == "vim-herdr-navigation"
        and .source.kind == "github"
        and .source.owner == "paulbkim-dev"
        and .source.repo == "vim-herdr-navigation"
        and .source.resolved_commit == $revision)
    | .plugin_root
' <<< "$plugins")

if [[ -n $plugin_root && -f "$plugin_root/herdr-plugin.toml" && -f "$plugin_root/navigate.sh" ]]; then
    exit 0
fi

exec herdr plugin install paulbkim-dev/vim-herdr-navigation \
    --ref "$revision" --yes
