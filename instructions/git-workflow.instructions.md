# Git Workflow Instructions

## Development Branch Completion

- Never merge a development branch directly into `main`, locally or remotely.
- Always push the development branch **and create** a pull/merge request
  targeting `main`; do not stop after pushing.
- After creating the pull/merge request, always open it in the browser.
- If creating the request is blocked by authentication or API access, report
  the blocker and provide the GitLab or GitHub URL needed to create it.
- This rule applies unless the user explicitly directs a different workflow.
