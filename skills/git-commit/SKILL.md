---
name: git-commit
description: 'Execute git commit with conventional commit message analysis, intelligent staging, and message generation. Use when user asks to commit changes, create a git commit, or mentions "/commit". Supports: (1) Auto-detecting type and scope from changes, (2) Generating conventional commit messages from diff, (3) Interactive commit with optional type/scope/description overrides, (4) Intelligent file staging for logical grouping'
license: MIT
allowed-tools: Bash
---

# Git Commit with Conventional Commits

## Overview

Create standardized, semantic git commits using the Conventional Commits specification. Analyze the actual diff to determine appropriate type, scope, and message.

## Conventional Commit Format

```
<type>[optional scope]: <description> (<Jira issue key>)

[optional body]

[optional footer(s)]
```

### Jira Issue References

We will add our Jira ticket key in the description in parentheses, e.g. `feat: add user login (PROJ-123)`. This allows us to easily track which commits relate to which Jira issues.

All commit messages must contain a Jira ticket reference matching:

```
\b\[?[A-Z]{2,10}-(?:\d+|DEV|DOCS)\]?\b
```

If the description is long, then add the ticket as a footer line:

```
feat: add something useful

Refs: JIRA-1960
```

## Commit Types

| Type       | Purpose                        |
| ---------- | ------------------------------ |
| `feat`     | New feature                    |
| `fix`      | Bug fix                        |
| `docs`     | Documentation only             |
| `style`    | Formatting/style (no logic)    |
| `refactor` | Code refactor (no feature/fix) |
| `perf`     | Performance improvement        |
| `test`     | Add/update tests               |
| `build`    | Build system/dependencies      |
| `ci`       | CI/config changes              |
| `chore`    | Maintenance/misc               |
| `revert`   | Revert commit                  |

## Breaking Changes

```
# Exclamation mark after type/scope
feat!: remove deprecated endpoint

# BREAKING CHANGE footer
feat: allow config to extend other configs

BREAKING CHANGE: `extends` key behavior changed
```

## Workflow

### 1. Analyze Diff

```bash
# If files are staged, use staged diff
git diff --staged

# If nothing staged, use working tree diff
git diff

# Also check status
git status --porcelain
```

### 2. Stage Files (if needed)

If nothing is staged or you want to group changes differently:

```bash
# Stage specific files
git add path/to/file1 path/to/file2

# Stage by pattern
git add *.test.*
git add src/components/*

# Interactive staging
git add -p
```

**Never commit secrets** (.env, credentials.json, private keys).

### 3. Generate Commit Message

Analyze the diff to determine:

- **Type**: What kind of change is this?
- **Scope**: What area/module is affected?
- **Description**: One-line summary of what changed (present tense, imperative mood, <72 chars)

### 4. Execute Commit

```bash
# Single line
git commit -m "<type>[scope]: <description>"

# Multi-line with body/footer
git commit -m "$(cat <<'EOF'
<type>[scope]: <description>

<optional body>

<optional footer>
EOF
)"
```

### Amend Follow-Up Corrections

When a user explicitly asks to amend, squash, or fold a correction into the
agent's earlier work (for example, "amend your earlier work" or "squash this
fix"), treat that as authorization to update the most recent agent-authored
commit rather than creating a separate fix commit.

1. Confirm `HEAD` is the relevant agent-authored commit and that no unrelated
   commits intervene.
2. Stage the corrected files and run the appropriate validation.
3. Use `git commit --amend --no-edit` to retain the original commit message,
   trailers, and logical history. Update the message only when the user asks
   for it or the amended scope makes it inaccurate.
4. If the commit has not been pushed, continue normally. If it has been pushed
   or is in a merge request, explain that updating it requires a history rewrite
   and obtain explicit approval before `git push --force-with-lease`. Never
   force-push `main` or `master`.
5. If the correction belongs to an older commit, or unrelated commits intervene,
   do not rewrite history without a separate explicit user request.

## Best Practices

- One logical change per commit
- Present tense: "add" not "added"
- Imperative mood: "fix bug" not "fixes bug"
- Reference issues: `Closes #123`, `Refs #456`
- Keep description under 72 characters

## Git Safety Protocol

- NEVER update git config
- NEVER run destructive commands (--force, hard reset) without explicit request
- NEVER skip hooks (--no-verify) unless user asks
- NEVER force push to main/master
- If commit fails due to hooks, fix and create NEW commit (don't amend)
- NEVER commit directly to main/master
