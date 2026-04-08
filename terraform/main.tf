
data "aws_vpc" "default" {
  default = true
}

resource "aws_key_pair" "atom-key" {
  key_name   = var.key_name
  public_key = var.key_pair_public_id
}

module "sg_jenkins" {
  source      = "./modules/security_group"
  name        = "sg_jenkins"
  description = "jenkins_security_group"
  vpc_id      = data.aws_vpc.default.id
  sg_tag      = "sg_jenkins"
  project_tag = var.project

  ingress = {
    ssh = {
      description = "SSH from my ipv4"
      from_port   = 22
      to_port     = 22
      ip_protocol = "tcp"
      cidr_ipv4   = var.my_ipv4_cidr
    }
    https = {
      description = "Port 8080 for all ipv4"
      from_port   = 8080
      to_port     = 8080
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
    }
    jenkins_port_from_sonar = {
      description                  = "Port 8080 for sonar"
      from_port                    = 8080
      to_port                      = 8080
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.sg_sonarqube.sg_id
    }
  }

  egress = {
    all_ipv4 = {
      description = "allow all ipv4"
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }

    all_ipv6 = {
      description = "allow all ipv6"
      ip_protocol = "-1"
      cidr_ipv6   = "::/0"
    }
  }

}


module "sg_sonarqube" {
  source      = "./modules/security_group"
  name        = "sg_sonarqube"
  description = "sonarqube_security_group"
  vpc_id      = data.aws_vpc.default.id
  sg_tag      = "sg_sonarqube"
  project_tag = var.project

  ingress = {
    ssh = {
      description = "SSH from my ipv4"
      from_port   = 22
      to_port     = 22
      ip_protocol = "tcp"
      cidr_ipv4   = var.my_ipv4_cidr
    }
    # sonar_port_from_my_ip = {
    #   description = "Port 9000 for my ip"
    #   from_port   = 9000
    #   to_port     = 9000
    #   ip_protocol = "tcp"
    #   cidr_ipv4   = var.my_ipv4_cidr
    # }
    sonar_port_from_jenkins = {
      description                  = "Port 9000 for my ip"
      from_port                    = 9000
      to_port                      = 9000
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.sg_jenkins.sg_id
    }
    nginx_port_from_my_ip = {
      description = "Port 80 for my ip"
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      cidr_ipv4   = var.my_ipv4_cidr
    }
  }

  egress = {
    all_ipv4 = {
      description = "allow all ipv4"
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }

    all_ipv6 = {
      description = "allow all ipv6"
      ip_protocol = "-1"
      cidr_ipv6   = "::/0"
    }
  }
}


module "ec2_jenkins" {
  source = "./modules/ec2"

  instance_tag  = "jenkins"
  project_tag   = var.project
  ami           = var.jenkins_ami
  instance_type = var.jenkins_instance_type
  key_name      = var.key_name
  sg_id         = module.sg_jenkins.sg_id
}

module "ec2_sonarqube" {
  source = "./modules/ec2"

  instance_tag  = "sonarqube"
  project_tag   = var.project
  ami           = var.sonarqube_ami
  instance_type = var.sonarqube_instance_type
  key_name      = var.key_name
  sg_id         = module.sg_sonarqube.sg_id
}


resource "aws_ecr_repository" "atomecrrepo" {
  name                 = "atomecrrepo"
  image_tag_mutability = "MUTABLE"
}