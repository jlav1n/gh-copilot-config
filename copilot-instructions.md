# Tool Selection

- Prefer native Copilot tools for file operations and code discovery:
  `lsp`, `rg`, `glob`, `view`, and `apply_patch`.
- Use Bash only when a native tool cannot perform the operation, such as for
  Git, Terraform, package-manager, or GitLab CLI commands.
- For GitLab snippets, use authenticated `glab api` requests instead of browser
  or unauthenticated HTTP access.
- Batch independent native tool calls whenever possible.
- When Bash is necessary, prefix the command with `rtk` in repositories that
  require it.
- Keep Bash command arguments and search patterns on one physical line unless
  a multiline command is required. This keeps previously approved command
  matchers stable and avoids unintentionally changing a search pattern.
- `grip` is installed for serving Markdown previews in the browser. Reuse it
  rather than installing another renderer when appropriate. Check its rendering
  backend first; do not send private documents to external rendering APIs.

# GitHub Copilot CLI Instructions

## Code Style & Formatting

### Whitespace
- Remove all trailing whitespace from files (no lines should end with spaces)
- If you edit a file, ensure that you do not introduce additional newlines at the end of the file
- Lines with only whitespace should contain only a newline character
- When generating files with `create` or `edit`, ensure clean whitespace
- If you edit files, use post-processing to strip trailing whitespace if the tool doesn't handle it automatically
- I have installed `pre-commit` and each repo has `.pre-commit-config.yaml` so use that when possible

### Python
- Follow PEP 8 conventions
- Use type hints where practical
- Keep functions focused and readable

### Terraform
- `terraform fmt` runs automatically via a Copilot hook after any `.tf` or `.tfvars` file is written — no need to run it manually.

## General Practices
- Make minimal, surgical changes
- Preserve existing functionality
- Update documentation when relevant

## Credentials and Access Blockers

- Never post a comment, ticket, or document that mentions missing, expired, or unauthorized gcloud/GCP credentials. Ask me to authenticate instead, then rerun the work and post only the verified results.

## Confluence Pages

- When creating or updating a Confluence page, set the page layout to **wide**.

## GCP Change Review for Merge Requests


## Git History
- When an implementation approach changes mid-stream on a branch, squash superseded commits before updating the remote branch or merge request.
- Keep separate commits only when they represent distinct, independently reviewable work, such as deliberate reordering, whitespace-only changes, or large separate changes.

## Scratch Files
- Do not write temporary files (MR descriptions, drafts, intermediate output) to `/tmp`; it is outside the allowed paths.
- Use `$(git rev-parse --git-dir)/copilot-tmp/` instead. It is inside the repository, is never tracked, and needs no `.gitignore` entry. Create the directory if needed.
- For long MR descriptions, write the body there with the `create` tool, then pass it with `glab api -X PUT projects/:id/merge_requests/<iid> -F description=@<file>` (or `glab mr create --description "$(cat <file>)"`). This avoids shell quoting problems with backticks.
- Delete the scratch files when done.
