
# --------------------------------------------------
# Application Load Balancer
# --------------------------------------------------

resource "aws_lb" "image" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [var.alb_security_group_id]
  subnets         = var.public_subnet_ids

  enable_deletion_protection = var.enable_deletion_protection
  enable_http2               = true
  drop_invalid_header_fields = true
  idle_timeout               = 60

  tags = merge(var.tags, {
    Name = "${var.project_name}-alb"
  })

  lifecycle {
    precondition {
      condition = (
        (var.certificate_arn == null && var.domain_name == null) ||
        (var.certificate_arn != null && var.domain_name != null)
      )
      error_message = "Provide both certificate_arn and domain_name, or leave both null."
    }
  }
}

# --------------------------------------------------
# Frontend Target Group
# --------------------------------------------------

resource "aws_lb_target_group" "frontend" {
  name        = "${var.project_name}-frontend-tg"
  port        = var.frontend_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  deregistration_delay = 30

  health_check {
    enabled             = true
    protocol            = "HTTP"
    path                = var.frontend_health_check_path
    port                = "traffic-port"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-frontend-tg"
  })
}

# --------------------------------------------------
# Backend Target Group
# --------------------------------------------------

resource "aws_lb_target_group" "backend" {
  name        = "${var.project_name}-backend-tg"
  port        = var.backend_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  deregistration_delay = 30

  health_check {
    enabled             = true
    protocol            = "HTTP"
    path                = var.backend_health_check_path
    port                = "traffic-port"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-backend-tg"
  })
}

# --------------------------------------------------
# HTTP Listener
# --------------------------------------------------

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.image.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = var.certificate_arn == null ? "forward" : "redirect"

    target_group_arn = (
      var.certificate_arn == null
      ? aws_lb_target_group.frontend.arn
      : null
    )

    dynamic "redirect" {
      for_each = var.certificate_arn != null ? [1] : []

      content {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }

  tags = var.tags
}

# --------------------------------------------------
# Backend Routing Rule — HTTP
# Only used when HTTPS is unavailable
# --------------------------------------------------

resource "aws_lb_listener_rule" "backend_http" {
  count = var.certificate_arn == null ? 1 : 0

  listener_arn = aws_lb_listener.http.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }

  condition {
    path_pattern {
      values = ["/api", "/api/*"]
    }
  }

  tags = var.tags
}

# --------------------------------------------------
# HTTPS Listener — Optional
# --------------------------------------------------

resource "aws_lb_listener" "https" {
  count = var.certificate_arn != null ? 1 : 0

  load_balancer_arn = aws_lb.image.arn
  port              = 443
  protocol          = "HTTPS"
  certificate_arn   = var.certificate_arn
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }

  tags = var.tags
}

# --------------------------------------------------
# Backend Routing Rule — HTTPS
# --------------------------------------------------

resource "aws_lb_listener_rule" "backend_https" {
  count = var.certificate_arn != null ? 1 : 0

  listener_arn = aws_lb_listener.https[0].arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }

  condition {
    path_pattern {
      values = ["/api", "/api/*"]
    }
  }

  tags = var.tags
}

locals {
  alb_origin = (
    var.certificate_arn != null
    ? "https://${var.domain_name}"
    : "http://${aws_lb.image.dns_name}"
  )
}