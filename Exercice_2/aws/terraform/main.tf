# ==========================================
# PROJET P5 - EXPERT DEVOPS
# Exercice 2 - Monitoring et logging
# Infrastructure AWS avec Terraform
# ==========================================

# Configuration de Terraform
terraform {
  required_version = ">= 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configuration du fournisseur AWS
provider "aws" {
  region  = "eu-north-1"
  profile = "p5-devops"
}

# Recherche d'une image Ubuntu 24.04
data "aws_ami" "ubuntu" {
  most_recent = true

  owners = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Enregistrement de notre clé SSH publique dans AWS
resource "aws_key_pair" "p5" {
  key_name   = "p5-exercice2-key"
  public_key = file(pathexpand("~/.ssh/p5_aws_ed25519.pub"))
}

# Recherche du VPC par défaut existant
data "aws_vpc" "default" {
  default = true
}

# Groupe de sécurité du serveur OpenSearch
resource "aws_security_group" "web" {
  name        = "p5-exercice2-sg"
  description = "Acces SSH pour OpenSearch - Exercice 2"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name     = "P5-Exercice2-SG"
    Project  = "P5-Expert-DevOps"
    Exercice = "2"
  }
}

# Autoriser SSH uniquement depuis notre adresse IP
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.web.id

  description = "SSH depuis mon adresse IP"
  cidr_ipv4   = var.ssh_allowed_cidr
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

# Autoriser les connexions sortantes
resource "aws_vpc_security_group_egress_rule" "outbound" {
  security_group_id = aws_security_group.web.id

  description = "Autoriser le trafic sortant"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

# Création du serveur EC2 Ubuntu
resource "aws_instance" "web" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "m7i-flex.large"
  key_name      = aws_key_pair.p5.key_name

  # Association du Security Group personnalisé
  vpc_security_group_ids = [aws_security_group.web.id]

  # Adresse IP publique pour SSH et Ansible
  associate_public_ip_address = true

  # Stockage du système et des données OpenSearch
  root_block_device {
    volume_type           = "gp3"
    volume_size           = 20
    encrypted             = true
    delete_on_termination = true
  }

  # Sécurisation du service de métadonnées EC2
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name        = "P5-Exercice2-OpenSearch"
    Environment = "Formation"
    Project     = "P5-Expert-DevOps"
    Exercice    = "2"
    Application = "OpenSearch"
  }
}