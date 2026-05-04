# Azure Terraform Infra Modules

Centralized Infrastructure as Code (IaC) repository containing reusable Terraform modules for approved Azure resource types.

## Repository Layout

- `provider.tf`: generic Azure provider template for project repositories
- `modules/`: reusable Terraform modules grouped by Azure resource type

## Usage Pattern

1. Select a module from `modules/`.
2. Reference it from your project repository with a module `source`.
3. Provide environment-specific inputs through variables or `*.tfvars`.

## Module Standards

Each module includes:

- `main.tf`
- `variables.tf`
- `outputs.tf`
- `README.md`

Design principles:

- No hardcoded business-specific values
- Strongly-typed variables
- Naming validation where practical
- `tags` + `default_tags` merged for all taggable resources
- Sensitive outputs flagged with `sensitive = true` when appropriate
