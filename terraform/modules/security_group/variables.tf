variable "name" {
  type = string
}

variable "description" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "sg_tag" {
  type = string
}
variable "project_tag" {
  type = string
}

variable "ingress" {
  type = map(object({
    description                  = optional(string, "Security group ingress")
    from_port                    = optional(number)
    to_port                      = optional(number)
    ip_protocol                  = optional(string)
    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    referenced_security_group_id = optional(string)
  }))
}


variable "egress" {
  type = map(object({
    description = optional(string, "Security group egress")
    from_port   = optional(number)
    to_port     = optional(number)
    ip_protocol = optional(string)
    cidr_ipv4   = optional(string)
    cidr_ipv6   = optional(string)
  }))
}
