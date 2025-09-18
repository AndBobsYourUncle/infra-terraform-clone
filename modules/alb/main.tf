# Application Load Balancer
resource "aws_lb" "main" {
  name               = "${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_security_group_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = var.enable_deletion_protection

  tags = {
    Name        = "${var.environment}-alb"
    Environment = var.environment
  }
}

# Default target group (for health checks)
resource "aws_lb_target_group" "default" {
  name        = "${var.environment}-default-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = var.health_check_path
    port                = var.health_check_port != null ? var.health_check_port : "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 3
  }

  tags = {
    Name        = "${var.environment}-default-target-group"
    Environment = var.environment
  }
}

# Default HTTP listener (redirects to HTTPS if certificate provided)
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  # If certificate is provided, redirect HTTP to HTTPS
  # Otherwise, forward to default target group
  dynamic "default_action" {
    for_each = var.certificate_arn != "" ? [1] : []
    content {
      type = "redirect"
      redirect {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
  }

  dynamic "default_action" {
    for_each = var.certificate_arn == "" ? [1] : []
    content {
      type = "forward"
      forward {
        target_group {
          arn = aws_lb_target_group.default.arn
        }
      }
    }
  }

  tags = {
    Name        = "${var.environment}-http-listener"
    Environment = var.environment
  }
}

# HTTPS listener (only if certificate provided)
resource "aws_lb_listener" "https" {
  count = var.certificate_arn != "" ? 1 : 0

  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = var.ssl_policy
  certificate_arn   = var.certificate_arn

  lifecycle {
    create_before_destroy = true
  }

  default_action {
    type = "forward"
    forward {
      target_group {
        arn = aws_lb_target_group.default.arn
      }
    }
  }

  tags = {
    Name        = "${var.environment}-https-listener"
    Environment = var.environment
  }
}