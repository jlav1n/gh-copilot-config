#!/usr/bin/env bash
# Copilot postToolUse hook: runs `terraform fmt` on Terraform files after they are written.

set -euo pipefail

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName // empty')

# Only act on file-writing tools
if [[ "$TOOL_NAME" != "edit" && "$TOOL_NAME" != "create" ]]; then
    exit 0
fi

TOOL_ARGS=$(echo "$INPUT" | jq -r '.toolArgs // empty')
FILE_PATH=$(echo "$TOOL_ARGS" | jq -r '.path // empty' 2>/dev/null)

if [[ -z "$FILE_PATH" ]]; then
    exit 0
fi

# Match Terraform-related file extensions
if [[ "$FILE_PATH" =~ \.(tf|tfvars|tfvars\.json)$ ]]; then
    if command -v terraform &>/dev/null; then
        terraform fmt "$FILE_PATH" >/dev/null 2>&1 || true
    fi
fi
