environment = "prod"

tags = {
  Owner      = "platform"
  Repository = "platform-iac-ecs"
  Env        = "prod"
}

# Set certificate_arn, public_base_url, and route53 records for a production domain.
# Enable github_deploy_enabled after populating github_deploy_repositories.

# ECR tags are immutable in prod: deploy with unique tags such as the git SHA, not "latest".
