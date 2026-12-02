# Module load-balancer

Application Load Balancer public (sous-réseaux publics), target group avec health check et listener HTTP 80.

Limite connue : pas de HTTPS (il faudrait un certificat ACM et un nom de domaine).

## Variables
| Nom | Type | Défaut | Description |
|---|---|---|---|
| name_prefix | string | - | Préfixe des ressources |
| vpc_id | string | - | VPC cible |
| public_subnet_ids | list(string) | - | Sous-réseaux de l'ALB |
| alb_security_group_id | string | - | SG de l'ALB |
| health_check_path | string | "/" | Chemin du health check |

## Sorties
`alb_dns_name`, `target_group_arn`
