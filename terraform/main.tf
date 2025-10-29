terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
    local = { source = "hashicorp/local", version = "~> 2.4" }
    tls = { source = "hashicorp/tls", version = "~> 4.0" }
  }
}
provider "aws" { region = var.aws_region }

data "aws_vpc" "default" { default = true }

data "aws_ami" "ubuntu_2004" {
  most_recent = true
  owners      = ["099720109477"]
  filter { name = "name", values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"] }
}

resource "tls_private_key" "ssh" { algorithm = "RSA" rsa_bits = 4096 }
resource "aws_key_pair" "generated" { key_name = "devops_assign_key" public_key = tls_private_key.ssh.public_key_openssh }

resource "local_file" "private_key_pem" {
  filename        = "${path.module}/terraform-key.pem"
  content         = tls_private_key.ssh.private_key_pem
  file_permission = "0600"
}

locals {
  instances = {
    controller = { name = "controller", has_eip = false }
    manager    = { name = "swarm-manager", has_eip = true }
    workera    = { name = "swarm-worker-a", has_eip = true }
    workerb    = { name = "swarm-worker-b", has_eip = true }
  }
}

resource "aws_security_group" "swarm" {
  name        = "devops_assign_sg"
  description = "Allow SSH, HTTP, HTTPS, and Swarm ports"
  vpc_id      = data.aws_vpc.default.id
  ingress { from_port = 22   to_port = 22   protocol = "tcp" cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 80   to_port = 80   protocol = "tcp" cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 443  to_port = 443  protocol = "tcp" cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 2377 to_port = 2377 protocol = "tcp" cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 7946 to_port = 7946 protocol = "tcp" cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 7946 to_port = 7946 protocol = "udp" cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 4789 to_port = 4789 protocol = "udp" cidr_blocks = ["0.0.0.0/0"] }
  egress  { from_port = 0 to_port = 0 protocol = "-1" cidr_blocks = ["0.0.0.0/0"] }
}

resource "aws_instance" "nodes" {
  for_each                    = local.instances
  ami                         = data.aws_ami.ubuntu_2004.id
  instance_type               = "t2.micro"
  key_name                    = aws_key_pair.generated.key_name
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.swarm.id]
  tags = { Name = each.value.name, Role = each.key }
}

resource "aws_eip" "ips" { for_each = { for k, v in local.instances : k => v if v.has_eip } instance = aws_instance.nodes[each.key].id domain = "vpc" }

output "controller_public_ip" { value = aws_instance.nodes["controller"].public_ip }
output "manager_public_ip"    { value = aws_eip.ips["manager"].public_ip }
output "workera_public_ip"    { value = aws_eip.ips["workera"].public_ip }
output "workerb_public_ip"    { value = aws_eip.ips["workerb"].public_ip }
output "ssh_private_key"      { value = "${path.module}/terraform-key.pem" sensitive = true }
