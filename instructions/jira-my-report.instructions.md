# My Jira Activity Report — Instructions

## Purpose

Generate a personal Jira report showing all tickets where I was the **Assignee**,
updated in the last 30 days, with creation date, start date, done date, and Add-on label count.

---

## Step 1 — Fetch Issues (Assignee Only)

```
Atlassian-jira_search(
  jql: "assignee = currentUser() AND updated >= -30d ORDER BY updated DESC",
  fields: "summary,status,labels,issuetype,created,customfield_10081,assignee",
  limit: 100
)
```

**Field reference** (from `jira.instructions.md`):
| UI Label | Field |
|----------|-------|
| Start Date | `customfield_10081` |
| Created | `created` |
| Status | `status.name` |
| Labels | `labels` (array) |

---

## Step 2 — Fetch Done Transition Dates

For all issues where `status.name == "Done"`, batch-fetch changelogs filtered to the
`status` field to find the exact date each ticket was moved to Done:

```
Atlassian-jira_batch_get_changelogs(
  issue_ids_or_keys: "<comma-separated Done ticket keys>",
  fields: "status"
)
```

Find the latest changelog entry where `to_string == "Done"` — that's the Done date.

> **Note:** The MCP output may contain `<concealed by 1Password>` inside the JSON string.
> Fix before parsing with:
> ```python
> import re
> cleaned = re.sub(r'\s*<concealed by 1Password>[^,\n}]*', ' "email": "REDACTED"', inner_str)
> ```

---

## Step 3 — Build the Report

For each issue, display:

| Column | Source |
|--------|--------|
| Key | `key` |
| Status | `status.name` (with emoji: ✅🟡🔵🔴⏸📋❌) |
| Created | `created[:10]` |
| Start Date | `customfield_10081.value` |
| Done Date | changelog: latest `to_string == "Done"` date |
| Start→Done | `(done_date - start_date).days` — flag ⚠️ if > 7d, 🚀 if 0d |

**Start date fallback:** If `customfield_10081` is empty, use `created` as the start date for the Start→Done calculation (and mark it as inferred, e.g. with `*`).
| Add-on | `"Yes"` if `"Add-on" in labels` |
| Summary | `summary` |

---

## Step 4 — Summary Stats

- Count by status
- 🚀 Same-day completions (Start→Done == 0)
- ⚠️ Tickets > 7 days Start→Done (investigate blockers), including tickets using the `created` fallback
- 🏷️ Add-on label count and percentage
