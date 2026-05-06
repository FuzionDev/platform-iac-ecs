# platform-iac ECS

Terraspace/Terraform infrastructure for generalized AWS ECS/Fargate service deployments.

## What This Provides

The `ecs_app` stack provisions:

- VPC, public/private subnets, Internet Gateway, route tables, and optional NAT.
- ECR repositories per service.
- ECS cluster and Fargate services.
- Task definitions for any number of services.
- Shared ALB, target groups, listener rules, HTTP, and optional HTTPS.
- IAM execution and task roles.
- CloudWatch log groups.
- Managed Secrets Manager placeholders per service.
- Optional RDS database and credentials secret.
- Optional Route53 alias record.

Use this branch for service-based deployments such as `frontend`, `backend`, `admin`, `website`, workers, or future APIs.

## Layout

```text
app/
  modules/
    alb/
    ecr_repositories/
    ecs_cluster/
    ecs_iam/
    ecs_services/
    log_groups/
    managed_secrets/
    network/
    rds_database/
    route53_alias/
    target_groups/
  stacks/
    ecs_app/
config/
  terraform/provider.tf
  stacks/ecs_app/tfvars/
```

Terraspace layers tfvars from `config/stacks/ecs_app/tfvars`. For example, `TS_ENV=dev terraspace up ecs_app` uses `base.tfvars` plus `dev.tfvars`.

## Deploy

```bash
bundle install
aws sts get-caller-identity
TS_ENV=dev terraspace plan ecs_app
TS_ENV=dev terraspace up ecs_app
```

Add or remove services by editing the `services` map in `config/stacks/ecs_app/tfvars/base.tfvars` or an environment tfvars file:

```hcl
services = {
  backend = {
    container_port       = 8080
    path_patterns        = ["/api/*"]
    listener_priority    = 120
    health_check_path    = "/health"
    cpu                  = 512
    memory               = 1024
    desired_count        = 2
    image_tag            = "latest"
    managed_secret_names = ["DATABASE_URL", "JWT_SECRET"]
    environment = {
      NODE_ENV = "production"
    }
    secrets = {
      STRIPE_SECRET_KEY = "arn:aws:secretsmanager:us-east-1:123456789012:secret:stripe"
    }
  }
}
```

If `create_ecr_repository = true`, the stack creates an ECR repository and uses `<repo_url>:<image_tag>` for the task definition. If you already build images elsewhere, set `create_ecr_repository = false` and provide `image_uri`.

For HTTPS, set `certificate_arn`. HTTP redirects to HTTPS by default. For DNS, set:

```hcl
route53 = {
  enabled        = true
  hosted_zone_id = "Z1234567890"
  record_name    = "app.example.com"
}
```

For RDS, set `database.enabled = true`. The generated password is stored in Secrets Manager and exposed through the sensitive output `database_credentials_secret_arn`. Terraform state will still contain generated secret material, so use a secured remote backend before production.

## Validation

```bash
terraform fmt -recursive
TS_ENV=dev terraspace build ecs_app
```
