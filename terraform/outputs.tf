output "instance_public_ip" {
  value = {
    ec2_jenkins   = module.ec2_jenkins.public_ip
    ec2_sonarqube = module.ec2_sonarqube.public_ip
  }
}

output "instance_private_ip" {
  value = {
    ec2_jenkins   = module.ec2_jenkins.private_ip
    ec2_sonarqube = module.ec2_sonarqube.private_ip
  }
}

output "ecr_repo_url" {
  value = aws_ecr_repository.atomecrrepo.repository_url
}