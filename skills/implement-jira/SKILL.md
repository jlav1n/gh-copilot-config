---
name: implement-jira
description: 'Full workflow for implementing a Jira ticket end-to-end. Use when the user says "implement JIRA-123", "work on ticket", or mentions "/implement". Covers: (1) Fetching ticket details from Jira, (2) Creating a correctly-named branch and moving ticket to In Progress, (3) Implementing the changes, (4) Committing with conventional commit messages, (5) Pushing and opening a merge request'
license: MIT
allowed-tools: Bash, Atlassian-jira_get_issue, Atlassian-jira_get_transitions, Atlassian-jira_transition_issue, Atlassian-jira_update_issue, Atlassian-jira_search_fields, Atlassian-jira_add_comment
---

# Implement Jira Ticket — End-to-End Workflow

This skill orchestrates the full lifecycle of implementing a Jira ticket:
fetch → branch → implement → commit → merge request.

Invoke the **git-branch**, **git-commit**, and **git-merge-request** skills at
the appropriate steps below.

---

## Step 1 — Fetch the Ticket

Use `Atlassian-jira_get_issue` to retrieve the ticket details:

```
fields: summary, description, status, comment, assignee, priority, labels
```

- Extract the **ticket key** (e.g., `JIRA-2112`), **summary**, and **description**.
- Read any comments for additional context or clarifications.
- If the description is vague or ambiguous, use `ask_user` to clarify before proceeding.

---

## Step 2 — Create a Branch

Invoke the **git-branch** skill to:

1. Derive a short, kebab-case branch slug from the ticket summary.
2. Create a branch named `<TICKET-KEY>/<slug>` (e.g., `JIRA-2112/manage-bq-datasets`).
   - Must match the regex: `(^revert)|\b[A-Z]{2,10}-(\d+|DEV|DOCS)[\/\-].*`
3. Transition the Jira ticket to **In Progress** and set `customfield_10081` (start date) to today.

---

## Step 3 — Implement

- Read relevant files, understand the existing patterns, and make the required changes.
- For complex work spanning multiple files or phases, write a `plan.md` in the session
  folder first and confirm the approach with the user before coding.
- Follow all repo-level instruction files (e.g., `.copilot/instructions/`) and any
  code style conventions already present in the codebase.
- Run existing tests/linters after making changes to confirm nothing is broken.

---

## Step 4 — Commit

Invoke the **git-commit** skill to:

1. Stage the relevant files.
2. Generate a conventional commit message that references the Jira ticket key.
   - Format: `<type>[scope]: <description> (<TICKET-KEY>)`
   - Example: `feat: manage BigQuery dataset lifecycle via Terraform (JIRA-2112)`

---

## Step 5 — Merge Request

> **Voice:** When writing the MR title and description, apply the **josh-voice** skill. Write in Josh Lavin's voice: clear, operational, team-oriented, explicit about tradeoffs. Use the Oxford comma. Follow Chicago style. Avoid hype and filler.

Invoke the **git-merge-request** skill to:

1. Push the branch.
2. Generate an MR title and description (Summary, Changes, Testing, Related).
3. Copy the description to the clipboard with `pbcopy`.
4. Open the MR creation URL in the browser with `open`.
5. Transition the Jira ticket to **In Progress** (if not already) and set the start date.

---

## Jira Comment (optional)

After pushing, optionally use `Atlassian-jira_add_comment` to post a brief note on the
ticket with the MR link. Apply the **josh-voice** skill when writing the comment — concise, direct, no filler. E.g.:

> MR opened: <url>

---

## Notes

- Never implement directly on `main`/`master` — always branch first.
- If the ticket is already **In Progress** or has an existing branch, check with the
  user before creating a new one.
- If the ticket is marked **Done** or **Closed**, warn the user and confirm intent.
- Prefer asking one clarifying question at a time using `ask_user` over making
  assumptions that could lead to incorrect implementation.
