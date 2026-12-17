# platform-iac ECS

Terraspace/Terraform infrastructure template for generalized AWS ECS/Fargate service deployments.

Prefer plain Terraform without Ruby? See [platform-iac-ecs-terraform](https://github.com/FuzionDev/platform-iac-ecs-terraform), the same stack driven by `terraform` and a Makefile.

## What This Provides

The `ecs_app` stack provisions:

- VPC, public/private subnets, Internet Gateway, route tables, and optional NAT.
- Optional VPC flow logs to CloudWatch, on in prod.
- Optional adoption of an existing VPC and subnet set.
- ECR repositories per service, with optional lifecycle policies and immutable tags in prod.
- ECS cluster, Fargate services, and task definitions for any number of services.
- Shared public ALB, target groups, listener rules, optional HTTPS, and optional URL rewrites.
- IAM execution and task roles, including optional per-service S3 bucket access.
- CloudWatch log groups, optional alarms, SNS email notifications, and monthly budget.
- Optional S3 application bucket with KMS encryption, versioning, lifecycle rules, and secure transport policy.
- Optional RDS database with snapshot restore, Terraform-generated credentials, or RDS-managed master user password.
- Route53 ALB alias and CNAME records.
- Optional GitHub Actions OIDC deploy role for ECS/ECR deployments.

Use this template for service-based deployments such as `frontend`, `backend`, `admin`, `website`, workers, or future APIs.

## Layout

```text
app/
  modules/
    alb/
    ecr_repositories/
    ecs_cluster/
    ecs_iam/
    ecs_services/
    github_deploy_iam/
    log_groups/
    network/
    rds_database/
    s3_bucket/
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
default_image_tag      = "latest"
database_service_name  = "backend"
app_bucket_service_name = "backend"

services = {
  backend = {
    container_port      = 8080
    path_patterns       = ["/api/*"]
    listener_priority   = 120
    health_check_path   = "/health"
    health_check_matcher = "200-399"
    cpu                 = 512
    memory              = 1024
    desired_count       = 2
    image_tag           = "latest"
    environment = {
      NODE_ENV = "production"
    }
    secrets = {
      JWT_SECRET = "secret-name:my-app/backend/JWT_SECRET"
    }
  }
}
```

If `create_ecr_repository = true`, the stack creates an ECR repository and uses `<repo_url>:<image_tag>`. If you already build images elsewhere, set `create_ecr_repository = false` and provide `image_uri`.

Secrets can be direct Secrets Manager ARNs or `secret-name:<name>` references. The `secret-name:` form resolves an existing Secrets Manager secret by name and grants the ECS execution role read access.

For HTTPS and DNS, set `certificate_arn`, `public_base_url`, and Route53 records:

```hcl
certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/example"
public_base_url = "https://app.example.com"

route53 = {
  enabled        = true
  hosted_zone_id = "Z1234567890"
  alias_record_names = [
    "example.com",
    "app.example.com",
  ]
  cname_records = {
    "www.example.com" = "example.com"
  }
}
```

For RDS, set `database.enabled = true`. By default Terraform generates a password and stores it in Secrets Manager, which means Terraform state contains generated secret material. For production, prefer a secured remote backend or set `manage_master_user_password = true` to let RDS manage the master secret.

When `database_service_name` is set, that service receives `DB_HOST`, `DB_NAME`, and `DB_PORT`. When RDS-managed master password is enabled, it also receives `DB_USER` and `DB_PASSWORD` from the RDS master secret.

For an application bucket, set `app_bucket.enabled = true`. When `app_bucket_service_name` is set, that service receives `S3_BUCKET` and `S3_REGION` and its task role gets bucket and KMS access.

For GitHub Actions deployments, set:

```hcl
github_deploy_enabled = true
github_deploy_repositories = [
  "FuzionDev/example-backend",
  "FuzionDev/example-frontend",
]
github_deploy_branches = ["main"]
```

Only one stack per AWS account should create the GitHub OIDC provider with `github_deploy_create_oidc_provider = true`; other stacks can reuse the account-level provider.

## Prod defaults

These settings default to `null`, which means on in `prod` and off everywhere else. Set them in tfvars to override:

```hcl
enable_flow_logs         = true        # VPC flow logs to CloudWatch
ecr_image_tag_mutability = "IMMUTABLE" # tags cannot be overwritten
```

VPC flow logs go to the CloudWatch log group `/vpc/<name>-<env>/flow-logs` and are kept for `flow_logs_retention_days` (30 by default). They cost about $0.50 per GB ingested, usually a few dollars a month for a small app.

In prod, ECR repositories default to IMMUTABLE tags, so a pushed tag can never be overwritten. Deploy prod with unique tags (for example the git commit SHA) instead of `latest`, or set `ecr_image_tag_mutability = "MUTABLE"`.

Findings that are by design in a public web template (internet-facing load balancer, HTTP before a certificate is set, outbound access to any address) are listed with reasons in `.trivyignore`, and Trivy scans the prod configuration.

## Validation

The template pins Ruby `3.3.6` and CI uses Terraform `1.15.5`; the stack requires Terraform `>= 1.15.0`.

In GitHub Actions, `ecs-platform.yml` checks formatting and builds and validates every environment on each pull request, and `trivy.yml` runs a report-only Trivy scan whose findings appear in the Security tab.

```bash
terraform fmt -check -recursive app config
AWS_REGION=us-east-1 TS_ENV=dev TS_VERSION_CHECK=0 bundle exec terraspace build ecs_app
terraform -chdir=.terraspace-cache/us-east-1/dev/stacks/ecs_app init -backend=false -input=false
terraform -chdir=.terraspace-cache/us-east-1/dev/stacks/ecs_app validate
```
