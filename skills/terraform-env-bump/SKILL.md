---
name: terraform-env-bump
description: 'How to promote Terraform module changes from dev to cert and prod by creating git tags and updating module references. Use when user asks about promoting Terraform changes, creating a new git tag for modules, or updating cert/prod module references. Covers: (1) Creating git tags with semantic versioning, (2) Updating cert environment module references, (3) Updating prod environment module references, (4) Best practices for promotion workflow'
license: MIT
allowed-tools: Bash
---

# Terraform Environment Promotion Workflow

How to manage Terraform resources across three environments: **dev**, **cert**, and **prod**.

## 📁 Where to Make Changes

- **Prefer `modules/`** for all changes whenever possible. Modules are reusable and environment-agnostic.
- Use `environments/<env>/` only for changes that are truly environment-specific and cannot be parameterized via variables.

## 🔗 How Each Environment Consumes Modules

| Environment | Module Source |
|-------------|--------------|
| `dev`       | Local path (`../../modules/<module-name>`) — always uses the latest code directly |
| `cert`      | Git remote with a pinned tag, e.g. `git@gitlab.com:.../dsol-access-control.git//modules/dsol-iam?ref=modules-v4.3.0` |
| `prod`      | Git remote with a pinned tag (same pattern as cert) |

Because **dev** sources modules locally, any change merged to the default branch is immediately live in dev after the next `terraform apply`.

## 🚀 Promoting Changes to Cert & Prod

Before doing anything, **ask the user** for the following if they have not already provided it:

1. **Which module(s)** are being promoted? (e.g. `modules/dsol-tools`, `modules/dsol-iam`)
2. **Which environment(s)** are being targeted? (`cert`, `prod`, or both)

Do not proceed until both are confirmed. If the user says "both", remind them that cert and prod must be promoted in **separate MRs** and ask which to start with.

Changes in `modules/` do **not** automatically apply to cert or prod. Promotion requires:

1. **Create a Git tag on `main`** using Semantic Versioning (`major.minor.patch`) prefixed with `modules-v`, e.g. `modules-v4.4.0`, then push it:
   ```sh
   git checkout main && git pull
   git tag modules-vX.Y.Z
   git push origin modules-vX.Y.Z
   ```
   - Patch: backwards-compatible bug fixes
   - Minor: new backwards-compatible functionality
   - Major: breaking changes

2. **Promote to Cert first** — open a separate MR that bumps the `?ref=` tag in `environments/cert/` files to the new tag.
   Gather the commit list for the MR description. For each module being bumped, you **must** scope the git log to only commits that touched that specific module directory. Always pass the module path as the final argument:
   ```sh
   git log --no-merges --format="%h %s" <old-tag>..<new-tag> -- modules/<module-name>/
   ```
   Example:
   ```sh
   git log --no-merges --format="%h %s" modules-v4.3.0..modules-v4.4.0 -- modules/dsol-tools/
   ```
   Do **not** omit the `-- modules/<module-name>/` path argument — without it, the log will include all repo commits between the tags, not just those relevant to the module being promoted.

3. We need to collect a list of Jira tickets from each Git commit included in the promotion. For each commit, extract the Jira ticket key (e.g., `JIRA-1992`) and include it in the MR description under a "Related Jira Tickets" section. If the commit description does not include a Jira ticket key, you should check that commit's entire commit message for any references to Jira tickets and include those as well. When creating the Git branch, it would be helpful to include these Jira ticket keys in the branch name, separated by slashes (e.g., `JIRA-1992/JIRA-1193/feature-description`) to make it easier to track which commits are being promoted (as long as we can fit them in a reasonable branch name length; if not then shorten accordingly).

   Use the following MR description format. Generate a conventional commit-style
   MR title that includes the associated Jira ticket key. Supply the complete
   generated description directly to `glab mr create`; do not leave MR creation
   to the browser form.

   ```markdown
   ## Summary

   Promotes the `<module-name>` module to **<env(s)>** by pinning to the `<new-tag>` git tag.

   <Add any relevant context about what this promotion covers.>

   ---

   ## Changes

   - `environments/<env>/main.tf` — bump module ref from `<old-tag>` to `<new-tag>`

   ---

   ## Commits Included (`<new-tag>`)

   | Commit | Description |
   |--------|-------------|
   | `<sha>` | <subject> |
   | `<sha>` | <subject> |

   ---

   ## Related Jira Tickets

   - [JIRA-XXXX](https://my.atlassian.net/browse/JIRA-XXXX)

   ---

   ## Checklist

   - [ ] `<new-tag>` tag created and pushed
   - [ ] `environments/cert/main.tf` updated
   - [ ] `environments/prod/main.tf` updated
   - [ ] Pre-commit hooks pass
   ```

4. **Promote to Prod separately** — after cert is validated, open another MR that bumps the `?ref=` tag in `environments/prod/` files. Include the same commit list in the MR description.

> ⚠️ Never bump cert and prod in the same MR.

When creating a Merge Request, push the promotion branch, then create the MR
noninteractively with `glab`. Provide the generated title and complete
description explicitly so `glab` does not open an editor or browser form:

```sh
git push -u origin HEAD
glab mr create --target-branch main --title "$title" --description "$description"
```

Write the generated description to `$(git rev-parse --git-dir)/copilot-tmp/mr.md` (not `/tmp`) and pass it with `--description "$(cat <file>)"`; delete it afterward.

Extract the MR URL from the `glab mr create` output and open the resulting MR
with `glab mr view <iid> --web`. Do not use `glab mr create --web` or rely on
the URL emitted by `git push`. Copying the generated description to the
clipboard with `pbcopy` is optional, not a substitute for creating the MR.

## 📋 Promotion Checklist

```
[ ] Change made in modules/ (preferred) or environments/<env>/ if env-specific
[ ] Dev validated (auto-applies from local module path)
[ ] New git tag created: modules-vX.Y.Z
[ ] Cert MR: bump ?ref= in environments/cert/ → merged & applied
[ ] Prod MR: bump ?ref= in environments/prod/ → merged & applied
```
