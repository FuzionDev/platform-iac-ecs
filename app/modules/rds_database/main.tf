resource "aws_security_group" "database" {
  count = var.database.enabled ? 1 : 0

  name        = "${var.name_prefix}-db-sg"
  description = "Allow ECS services to reach RDS"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Database from ECS services"
    from_port       = var.database.port
    to_port         = var.database.port
    protocol        = "tcp"
    security_groups = [var.service_security_group_id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db-sg"
  })
}

resource "aws_db_subnet_group" "this" {
  count = var.database.enabled ? 1 : 0

  name       = "${var.name_prefix}-db-subnets"
  subnet_ids = var.private_subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db-subnets"
  })
}

resource "random_password" "database" {
  count = var.database.enabled ? 1 : 0

  length  = 32
  special = true
}

resource "aws_secretsmanager_secret" "database" {
  count = var.database.enabled ? 1 : 0

  name        = "${var.name_prefix}/database/credentials"
  description = "Database credentials for ${var.name_prefix}"

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-database-credentials"
  })
}

resource "aws_db_instance" "this" {
  count = var.database.enabled ? 1 : 0

  identifier                = "${var.name_prefix}-db"
  engine                    = var.database.engine
  engine_version            = var.database.engine_version
  instance_class            = var.database.instance_class
  allocated_storage         = var.database.allocated_storage
  max_allocated_storage     = var.database.max_allocated_storage
  db_name                   = var.database.db_name
  username                  = var.database.username
  password                  = random_password.database[0].result
  port                      = var.database.port
  multi_az                  = var.database.multi_az
  publicly_accessible       = var.database.publicly_accessible
  db_subnet_group_name      = aws_db_subnet_group.this[0].name
  vpc_security_group_ids    = [aws_security_group.database[0].id]
  deletion_protection       = var.database.deletion_protection
  skip_final_snapshot       = var.database.skip_final_snapshot
  final_snapshot_identifier = var.database.skip_final_snapshot ? null : "${var.name_prefix}-db-final"
  backup_retention_period   = var.database.backup_retention_period

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-db"
  })
}

resource "aws_secretsmanager_secret_version" "database" {
  count = var.database.enabled ? 1 : 0

  secret_id = aws_secretsmanager_secret.database[0].id
  secret_string = jsonencode({
    username = var.database.username
    password = random_password.database[0].result
    engine   = var.database.engine
    host     = aws_db_instance.this[0].address
    port     = aws_db_instance.this[0].port
    dbname   = var.database.db_name
  })
}
