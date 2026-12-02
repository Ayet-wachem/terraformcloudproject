output "vpc_id" {
  description = "ID du VPC"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "IDs des sous-reseaux publics"
  value       = module.network.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "IDs des sous-reseaux prives applicatifs"
  value       = module.network.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  description = "IDs des sous-reseaux prives base de donnees"
  value       = module.network.private_db_subnet_ids
}

output "alb_dns_name" {
  description = "URL (DNS) du Load Balancer"
  value       = module.load_balancer.alb_dns_name
}

output "asg_name" {
  description = "Nom de l'Auto Scaling Group"
  value       = module.compute.asg_name
}

output "assets_bucket_name" {
  description = "Nom du bucket S3"
  value       = module.storage.bucket_name
}

output "db_endpoint" {
  description = "Adresse de connexion de la base (privee)"
  value       = module.database.db_endpoint
}

output "db_secret_arn" {
  description = "ARN du secret contenant le mot de passe de la base"
  value       = module.database.master_secret_arn
}

# test pipeline CI
