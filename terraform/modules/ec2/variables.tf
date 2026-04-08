variable "instance_tag" {
    type = string
}
variable "project_tag" {
    type = string
}
variable "ami" {
    type = string
}
variable "instance_type" {
    type = string
}
variable "sg_id" {
    type = string
}
variable "key_name" {
    type = string
}

variable "volume_size" {
  type    = number
  default = 8  
}

variable "volume_type" {
  type    = string
  default = "gp3"
}

variable "delete_on_termination" {
  type = bool
  default = true
}

