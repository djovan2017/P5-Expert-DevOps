output "instance_id" {
  description = "Identifiant de l'instance EC2"
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Adresse IP publique de l'instance EC2"
  value       = aws_instance.web.public_ip
}

output "public_dns" {
  description = "Nom DNS public de l'instance EC2"
  value       = aws_instance.web.public_dns
}

output "ssh_command" {
  description = "Commande de connexion SSH au serveur"
  value       = "ssh -i ~/.ssh/p5_aws_ed25519 ubuntu@${aws_instance.web.public_ip}"
}

output "ssh_tunnel_command" {
  description = "Commande du tunnel SSH pour OpenSearch Dashboards"
  value       = "ssh -i ~/.ssh/p5_aws_ed25519 -N -o ExitOnForwardFailure=yes -L 127.0.0.1:5602:127.0.0.1:5601 ubuntu@${aws_instance.web.public_ip}"
}

output "dashboard_url" {
  description = "URL locale de OpenSearch Dashboards via le tunnel SSH"
  value       = "http://localhost:5602"
}