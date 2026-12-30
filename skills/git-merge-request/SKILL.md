---
name: git-merge-request
description: 'How to create and manage git merge requests effectively. Use when user asks about merge requests, creating a new merge request, or mentions "/merge-request". Covers: (1) Creating merge requests with clear titles and descriptions, (2) Best practices for merge request descriptions, (3) Managing merge requests with git commands, (4) Reviewing and merging strategies'
license: MIT
allowed-tools: Bash, Atlassian-jira_get_transitions, Atlassian-jira_transition_issue, Atlassian-jira_update_issue, Atlassian-jira_search_fields
---

# Git Merge Requests

- If the user asks you to create a merge request, ensure you are already on a feature branch (not main). Push the current branch, generate the complete title and description, create the merge request noninteractively with `glab`, and open the resulting URL in the browser.
  - If you are not on a feature branch, prompt the user to create one first using the guidelines in the "git-branch" skill.
  - You may need to unroll any previous commits that were made on the main branch and rebase them onto the feature branch before pushing, to ensure a clean merge request.

## Anti-Patterns

This skill is solely designed for creating merge requests. It does not handle merging, rebasing, or resolving conflicts. If the user asks you to merge a branch, rebase, or resolve conflicts, politely decline and refer them to the "git-merge" skill.

## Pre-Push Checks

### Make recipes

Before pushing, check whether the repo has a `make changelog` target (look for a `Makefile` with a `changelog` rule, or a `README` that mentions `make changelog`). If it does:

1. Run `make changelog` and commit any resulting changes with a message like `chore: update changelog (TICKET-123)`.
2. Then proceed to push.

### GitLab CLI

Do not use the `gpsup` alias or `glab mr create --web`; `--web` opens the GitLab form rather than creating the merge request noninteractively.

This requires the user to have already installed the GitLab CLI (`glab`) and authenticated it with their GitLab account. If the user does not have `glab` installed, prompt them to install it first. If commands fail, they may need to run `glab auth login` to authenticate (you could run on their behalf). Assume that `glab` is installed and authenticated unless the user reports otherwise -- you can always use `glab auth status` if you need to check why a command failed.

## MR Title and Description

> **Voice:** When writing the MR title and description, apply the **josh-voice** skill. Write in Josh Lavin's voice: clear, operational, team-oriented, explicit about tradeoffs. Use the Oxford comma. Follow Chicago style. Avoid hype and filler.

Before creating the merge request, generate a formatted MR title and description based on the branch commits:

1. Run `git log --reverse origin/main..HEAD --format="%s%n%b"` and `git diff origin/main..HEAD --stat` to gather commit info.
2. Generate:
   - **Title**: a single conventional commit-style summary covering the overall change, including the Jira ticket key, e.g. `ci: fix semantic-release and add changelog enforcement (JIRA-1960)`
   - **Description**: unindented markdown with sections: `## Summary`, `## Changes`, `## Testing` (checklist), `## Related` (Jira refs)
   - In `## Changes`, always list commits in chronological order, from oldest to newest. Include a bullet list of all commits (from the git log output) followed by one `###` subsection per commit with details in the same order.
3. If a `PULL_REQUEST_TEMPLATE.md` file exists, read it and incorporate the generated description in the appropriate section while preserving the rest of the template.
4. Determine the target branch, push the source branch, and create the merge request without prompting:

   ```bash
   target_branch="$(git rev-parse --abbrev-ref --symbolic-full-name @{upstream} 2>/dev/null | sed 's|^origin/||' || git remote show origin | awk '/HEAD branch/ {print $NF}')"
   git push -u origin HEAD
   glab mr create --target-branch "$target_branch" --title "$title" --description "$description"
   ```

   The `title` and `description` variables must contain the generated content from steps one through three. Do not pass `--web` or `--fill`; providing the title and description prevents the CLI from opening an interactive editor or web form.
5. Extract the merge request URL from the `glab mr create` output and open it in the browser with `open "<url>"`.

   Use the repo's git directory for scratch files, not `/tmp`. Write the MR body to `$(git rev-parse --git-dir)/copilot-tmp/mr.md` with the `create` tool; this path is inside the repository, is never tracked, and needs no permission prompt. Run `mkdir -p "$(git rev-parse --git-dir)/copilot-tmp"` first if the directory is missing. Do not ask the user before writing this file. Use this for every MR description, not only long or backtick-heavy ones. Then use `--description "$(cat <file>)"` or, when updating, `glab api -X PUT projects/:id/merge_requests/<iid> -F description=@<file>`. `glab mr update --description` rejects backticks and `$(...)`. Never pass an empty command substitution; it blanks the description. Delete the file afterward.

### For environment promotion MRs (cert/prod module bumps)

When creating a promotion MR, the `## Changes` section must include the output of:
```
git log --reverse --no-merges --format="%s" <old-tag>..<new-tag> modules/<module-name>/
```
as a bullet list, so reviewers can see exactly what is being promoted.

## Jira Ticket — In Progress

After pushing, transition the associated Jira ticket to "In Progress" and set its start date **only if it is not already In Progress**:

1. Extract the Jira ticket key from the branch name (e.g., `JIRA-19660).
2. Use `jira_get_transitions` to find the available transitions — but first check the current issue status with `jira_get_issue`. If it is already "In Progress", skip steps 3 and 4.
3. Call `jira_transition_issue` with the "In Progress" transition ID.
4. Call `jira_update_issue` to set the start date field (`customfield_10081`) to today's date (`date +%Y-%m-%d`).
   - Note: `startDate` and `customfield_10015` do NOT work — always use `customfield_10081`.
5. Confirm to the user that the ticket has been moved to In Progress with the start date set (or that it was already In Progress).

## Related skills

- `git-commit` if you need to make a commit before creating the MR.
