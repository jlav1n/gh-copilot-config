#!/bin/bash

# ============================================================================
# Sync Copilot configuration files between ~/.copilot/ and this repo.
#
# Usage:
#   ./sync.sh          # pull from ~/.copilot/ into repo (default)
#   ./sync.sh --push   # push from repo into ~/.copilot/
# ============================================================================

set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly COPILOT_DIR="${HOME}/.copilot"

# Files and directories to sync (relative to both roots)
readonly SYNC_ITEMS=(
    agents
    copilot-instructions.md
    hooks
    instructions
    lsp-config.json
    mcp-config.json
    skills
)

usage() {
    echo "Usage: $(basename "$0") [--push | --pull]"
    echo ""
    echo "  --pull  (default) Copy files from ~/.copilot/ into this repo"
    echo "  --push            Copy files from this repo into ~/.copilot/"
    exit 0
}

sync_items() {
    local src="$1"
    local dst="$2"
    local warn="$3"

    echo "Syncing: ${src} → ${dst}"
    [[ "$warn" == "true" ]] && echo "Warning: files in ${dst} not present in source will NOT be removed."
    for item in "${SYNC_ITEMS[@]}"; do
        local src_path="${src}/${item}"
        if [[ ! -e "$src_path" ]]; then
            echo "  skip  ${item} (not found in source)"
            continue
        fi
        rsync -av "${src_path}" "${dst}/"
    done
}

rebuild_hooks_json() {
    local hooks_dir="${SCRIPT_DIR}/hooks"
    local output="${hooks_dir}/hooks.json"
    local sources=()

    while IFS= read -r -d '' f; do
        [[ "$(basename "$f")" == "hooks.json" ]] && continue
        sources+=("$f")
    done < <(find "$hooks_dir" -maxdepth 1 -name "*.json" -print0 | sort -z)

    if [[ ${#sources[@]} -eq 0 ]]; then
        echo "  skip  hooks.json rebuild (no individual hook files found)"
        return
    fi

    echo "  rebuild  hooks/hooks.json from: ${sources[*]##*/hooks/}"
    jq -s '{version: 1, hooks: {postToolUse: [.[].hooks.postToolUse[]?]}}' \
        "${sources[@]}" > "$output"
}

main() {

    local direction="pull"

    for arg in "$@"; do
        case "$arg" in
            --push) direction="push" ;;
            --pull) direction="pull" ;;
            -h|--help) usage ;;
            *) echo "Unknown option: $arg"; usage ;;
        esac
    done

    if [[ ! -d "$COPILOT_DIR" ]]; then
        echo "Error: ${COPILOT_DIR} does not exist" >&2
        exit 1
    fi

    if [[ "$direction" == "push" ]]; then
        rebuild_hooks_json
        sync_items "$SCRIPT_DIR" "$COPILOT_DIR" "true"
    else
        sync_items "$COPILOT_DIR" "$SCRIPT_DIR" "false"
        rebuild_hooks_json
    fi

    echo "Done."
}

main "$@"
