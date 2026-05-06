aws_region  = "us-east-1"
name        = "platform"
environment = "dev"

tags = {
  Owner      = "platform"
  Repository = "platform-iac"
}

vpc_cidr             = "10.20.0.0/16"
availability_zones   = []
public_subnet_cidrs  = ["10.20.0.0/24", "10.20.1.0/24"]
private_subnet_cidrs = ["10.20.10.0/24", "10.20.11.0/24"]
enable_nat_gateway   = true
single_nat_gateway   = true

default_service_name = "website"
certificate_arn      = null

route53 = {
  enabled = false
}

services = {
  website = {
    container_port        = 3000
    desired_count         = 1
    cpu                   = 256
    memory                = 512
    image_tag             = "latest"
    path_patterns         = ["/*"]
    listener_priority     = 100
    health_check_path     = "/"
    managed_secret_names  = []
    environment           = {}
    secrets               = {}
    create_ecr_repository = true
  }

  frontend = {
    container_port        = 3000
    desired_count         = 1
    cpu                   = 256
    memory                = 512
    image_tag             = "latest"
    path_patterns         = ["/app/*"]
    listener_priority     = 110
    health_check_path     = "/"
    managed_secret_names  = []
    environment           = {}
    secrets               = {}
    create_ecr_repository = true
  }

  backend = {
    container_port        = 8080
    desired_count         = 1
    cpu                   = 512
    memory                = 1024
    image_tag             = "latest"
    path_patterns         = ["/api/*"]
    listener_priority     = 120
    health_check_path     = "/health"
    managed_secret_names  = ["DATABASE_URL", "JWT_SECRET"]
    environment           = {}
    secrets               = {}
    create_ecr_repository = true
  }

  admin = {
    container_port        = 3000
    desired_count         = 1
    cpu                   = 256
    memory                = 512
    image_tag             = "latest"
    path_patterns         = ["/admin/*"]
    listener_priority     = 130
    health_check_path     = "/"
    managed_secret_names  = []
    environment           = {}
    secrets               = {}
    create_ecr_repository = true
  }
}

database = {
  enabled = false
}
