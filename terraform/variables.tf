variable "region" {}

variable "zone" {}

variable "project" {
  default = "Atom-Project"
}

variable "jenkins_instance_type" {}
variable "jenkins_ami" {}

variable "sonarqube_instance_type" {}
variable "sonarqube_ami" {}

variable "key_name" {}
variable "key_pair_public_id" {}

variable "my_ipv4_cidr" {}