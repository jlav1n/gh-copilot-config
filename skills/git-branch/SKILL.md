---
name: git-branch
description: 'How to create and manage git branches effectively. Use when user asks about branching, creating a new branch, or mentions "/branch". Covers: (1) Creating branches with meaningful names, (2) Best practices for branch naming conventions, (3) Managing branches with git commands, (4) Merging and rebasing strategies'
license: MIT
allowed-tools: Bash, Atlassian-jira_get_transitions, Atlassian-jira_transition_issue, Atlassian-jira_update_issue, Atlassian-jira_search_fields
---

# Git Branching Best Practices

- always create a new branch for each feature, bug fix, or task. This keeps the main branch clean and allows for easier code reviews and testing.
- use descriptive branch names that indicate the purpose of the branch. A common convention is to use the format `<type>/<ticket>-<description>`, where:
  - `<type>` is the type of work (e.g., `feature`, `bugfix`, `hotfix`, `chore`)
  - `<ticket>` is the associated Jira ticket number (e.g., `JIRA-123`)
  - `<description>` is a brief description of the work (e.g., `add-login`)
  - example branch name: `feature/JIRA-123-add-login`
- avoid using generic branch names like `feature/new-feature` or `bugfix/fix-bug`, as they do not provide enough context about the work being done.
- it can also be helpful to include the user's first initial + last name in the branch name for better traceability (e.g., `feature/JIRA-123-add-login-jdoe`), but this is optional and depends on your team's preferences.

## Commands to Create and Manage Branches

- Before creating a task branch, update the local `main` branch from the remote:
  `git checkout main && git pull --ff-only origin main`. Create the new branch from
  that updated `main` so it includes all current merged work.
- To create a new branch, use our shell alias "gco": `gco -b <branch-name>`
  - there is no need to ask the user to approve new branches
- To rebase a branch to get the last changes from the main branch, use: `git pull --rebase origin main`
- If the user asks you to interactively rebase a branch, use: `git rebase --interactive --autosquash origin/main`

## Jira Tickets

When the user mentions a Jira ticket (e.g., "JIRA-123"), the bot should:

- Mention the ticket number in the branch name (e.g., `feature/JIRA-123-add-login`). We have a Git branch requirement that is a regular expression, which requires the branch name to include the Jira ticket number in the format `JIRA-123`.
  - currently this regex is `(^revert)|\b[A-Z]{2,10}-(\d+|DEV|DOCS)[\/-].*`
- When creating the branch, it's a good time to move the Jira ticket to the "In Progress" status if it's not already there. This can be done using Jira's API or through a workflow rule in Jira.

### Workflow Rules

- Whenever transitioning a Jira issue to **In Progress**, also set the start date (`customfield_10081`) to today's date.

### Date Fields

| Label in UI  | Field name  | Notes |
|--------------|-------------|-------|
| Start date   | `customfield_10081` | `startDate` and `customfield_10015` do NOT work |
| Due date     | `duedate`   | Standard Jira field |
