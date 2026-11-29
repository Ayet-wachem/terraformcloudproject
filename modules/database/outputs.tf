output "db_endpoint" {
  description = "Adresse de connexion de la base (privee)"
  value       = aws_db_instance.this.endpoint
}

output "db_port" {
  description = "Port de la base"
  value       = aws_db_instance.this.port
}

output "master_secret_arn" {
  description = "ARN du secret Secrets Manager contenant le mot de passe"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
