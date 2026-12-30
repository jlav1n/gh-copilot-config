# Terraform Conventions

## Security

- Never commit sensitive information to version control. This includes
  Terraform state files, plan files, and any other files that may contain
  secrets.
- Always mark sensitive variables in Terraform configurations using the
  `sensitive = true` attribute.

# Modularity

- If the same code will be used across multiple environments, consider creating
  a module for it. This promotes code reuse and maintainability. A good pattern
  is a local `modules/` directory for modules that are only used in the current
  repository, and a `terraform-modules` repository for modules that are shared
  across multiple repositories.

## Maintainability

- Never run `terraform plan` unless the user explicitly asks for it.
- Never delete or overwrite a Terraform plan file, including `terraform.tfplan`,
  without the user's explicit permission. Check the destination before running a
  command that writes a plan; if it exists, ask before overwriting it. Do not
  treat plan files as disposable scratch files.
- For local Terraform commands, always use the version selected by `tfenv`.
- Do not run Terraform in Docker containers; use `tfenv` to install or select
  the required version instead.
- Use `locals` for values that are used more than twice in a module. This
  improves readability and maintainability.
- Avoid using `depends_on` if the resource already has an implicit dependency.
