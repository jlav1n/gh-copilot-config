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

<!-- rtk-instructions v2 -->
# RTK — Token-Optimized CLI

**rtk** is a CLI proxy that filters and compresses command outputs, saving 60-90% tokens.

## Rule

Always prefix shell commands with `rtk`:

```bash
# Instead of:              Use:
git status                 rtk git status
git log -10                rtk git log -10
cargo test                 rtk cargo test
docker ps                  rtk docker ps
kubectl get pods           rtk kubectl pods
```

## Meta commands (use directly)

```bash
rtk gain              # Token savings dashboard
rtk gain --history    # Per-command savings history
rtk discover          # Find missed rtk opportunities
rtk proxy <cmd>       # Run raw (no filtering) but track usage
```
<!-- /rtk-instructions -->
