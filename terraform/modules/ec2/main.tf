resource "aws_instance" "this" {
  ami = var.ami
  instance_type = var.instance_type
  key_name = var.key_name
  vpc_security_group_ids = [var.sg_id]
  
  root_block_device {
    volume_size = var.volume_size
    volume_type = var.volume_type
    delete_on_termination = var.delete_on_termination
  }

  tags = {
    Name = var.instance_tag,
    Project = var.project_tag
  }
}