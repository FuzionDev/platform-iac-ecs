resource "aws_lb_target_group" "service" {
  for_each = var.services

  name                 = "${substr(var.name_prefix, 0, 16)}-${substr(each.key, 0, 12)}"
  port                 = each.value.container_port
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = var.vpc_id
  deregistration_delay = 30

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200-399"
    path                = each.value.health_check_path
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 3
  }

  tags = merge(var.tags, {
    Name    = "${var.name_prefix}-${each.key}-tg"
    Service = each.key
  })
}
