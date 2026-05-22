# Contributing

## Adding a new template

1. Create a new directory under `templates/<name>/`.
2. Follow the structure of an existing template — `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `backend.tf`, per-environment tfvars under `environments/`, and a `deploy.yml` workflow under `.github/workflows/`.
3. Add a `workflow_dispatch` trigger to the template's workflow with the same input schema as existing templates.
4. Register the new template in `.github/workflows/self-service.yml` — add it to the `template` input options and the router `case` block.
5. Document the template in `docs/<name>.md`.

## Commit conventions

This project follows [Conventional Commits](https://www.conventionalcommits.org/).

```
feat(templates): add ecs-fargate template
fix(network): correct NAT gateway count variable
docs(readme): add container template usage example
```

## Testing templates locally

```bash
cd templates/network
terraform init -backend=false
terraform validate
terraform plan -var-file=environments/dev/dev.tfvars -var="aws_role_arn=arn:aws:iam::000000000000:role/test"
```
