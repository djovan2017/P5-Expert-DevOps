terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.16"
    }
  }

  required_version = ">= 1.2.0"
}

# ==================================================
# PROVIDER AWS
# ==================================================

provider "aws" {
  region  = "eu-north-1"
  profile = "p5-devops"
}

# ==================================================
# PAIRE DE CLES SSH
# ==================================================

resource "aws_key_pair" "generated_key" {
  key_name   = "p5-exercice3-key"
  public_key = file(pathexpand("~/.ssh/p5_aws_ed25519.pub"))
}

# ==================================================
# SERVEURS APPLICATIFS
# ==================================================

resource "aws_instance" "webserver" {
  count         = 2
  ami           = "ami-086cdc5fb4423be9f"
  instance_type = "t3.micro"

  tags = {
    Name = "OpenClassrooms-P5-Webserver-${count.index}"
  }

  vpc_security_group_ids = [
    aws_security_group.my_security_group.id
  ]

  key_name = aws_key_pair.generated_key.key_name

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file(pathexpand("~/.ssh/p5_aws_ed25519"))
    host        = self.public_ip
  }

  provisioner "remote-exec" {
    script = "./install-webserver.sh"
  }
}

# ==================================================
# SERVEUR HAPROXY
# ==================================================

resource "aws_instance" "haproxy" {
  ami           = "ami-086cdc5fb4423be9f"
  instance_type = "t3.micro"

  tags = {
    Name = "OpenClassrooms-P5-HAProxy"
  }

  vpc_security_group_ids = [
    aws_security_group.my_security_group.id
  ]

  key_name = aws_key_pair.generated_key.key_name

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file(pathexpand("~/.ssh/p5_aws_ed25519"))
    host        = self.public_ip
  }

  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y haproxy",
      "sudo systemctl enable --now haproxy"
    ]
  }
}

# ==================================================
# SECURITY GROUP
# ==================================================

resource "aws_security_group" "my_security_group" {
  name = "OpenClassrooms-P5-EDO"

  # Connexion SSH depuis le poste local
  ingress {
    description = "SSH depuis le poste local"
    cidr_blocks = [var.ssh_allowed_cidr]
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
  }

  # Connexion SSH depuis la console AWS
  ingress {
    description = "EC2 Instance Connect Stockholm"
    cidr_blocks = ["13.48.4.200/30"]
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
  }

  # Acces HTTP aux applications
  ingress {
    description = "Acces HTTP"
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
  }

  # Autoriser le trafic sortant
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==================================================
# VARIABLES
# ==================================================

variable "ssh_allowed_cidr" {
  type        = string
  description = "Adresse IPv4 autorisee pour les connexions SSH"
}

# ==================================================
# OUTPUTS - CONNEXIONS SSH
# ==================================================

output "webserver_ssh" {
  description = "Commandes SSH des serveurs applicatifs"

  value = {
    for i in aws_instance.webserver :
    i.tags.Name => "ssh -i ~/.ssh/p5_aws_ed25519 -o IdentitiesOnly=yes ubuntu@${i.public_ip}"
  }
}

output "haproxy_ssh" {
  description = "Commande SSH du serveur HAProxy"

  value = "ssh -i ~/.ssh/p5_aws_ed25519 -o IdentitiesOnly=yes ubuntu@${aws_instance.haproxy.public_ip}"
}

# ==================================================
# OUTPUTS - ACCES HTTP
# ==================================================

output "haproxy_http" {
  description = "URL du Load Balancer HAProxy"

  value = "http://${aws_instance.haproxy.public_ip}"
}

output "webserver_http" {
  description = "URLs des serveurs applicatifs"

  value = {
    for i in aws_instance.webserver :
    i.tags.Name => "http://${i.public_ip}"
  }
}

# ==================================================
# OUTPUTS - ADRESSES IP PRIVEES
# ==================================================

output "webserver_private_ips" {
  description = "Adresses IP privees des serveurs applicatifs"

  value = {
    for i in aws_instance.webserver :
    i.tags.Name => i.private_ip
  }
}

output "haproxy_private_ip" {
  description = "Adresse IP privee du serveur HAProxy"

  value = aws_instance.haproxy.private_ip
}