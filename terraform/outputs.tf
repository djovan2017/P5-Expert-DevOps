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

output "application_url" {
  description = "URL HTTP de l'application Angular"
  value       = "http://${aws_instance.web.public_ip}"
}
