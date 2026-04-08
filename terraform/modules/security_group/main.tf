resource "aws_security_group" "this" {
  name        = var.name
  description = var.description
  vpc_id      = var.vpc_id

  tags = {
    Name    = var.sg_tag,
    Project = var.project_tag
  }
}


resource "aws_vpc_security_group_ingress_rule" "this" {

  for_each = {
    for k,v in var.ingress : k => v
  }

  description       = each.value.description
  security_group_id = aws_security_group.this.id
  ip_protocol       = each.value.ip_protocol

  from_port         = try(each.value.from_port, null)
  to_port           = try(each.value.to_port , null)
  cidr_ipv4         = try(each.value.cidr_ipv4, null)
  cidr_ipv6         = try(each.value.cidr_ipv6, null)
  referenced_security_group_id = try(each.value.referenced_security_group_id, null)
}


resource "aws_vpc_security_group_egress_rule" "this" {

  for_each = {
    for k,v in var.egress : k => v
  }

  description       = each.value.description
  security_group_id = aws_security_group.this.id
  ip_protocol       = each.value.ip_protocol

  from_port         = try(each.value.from_port, null)
  to_port           = try(each.value.to_port , null)
  cidr_ipv4         = try(each.value.cidr_ipv4, null)
  cidr_ipv6         = try(each.value.cidr_ipv6, null)
}
