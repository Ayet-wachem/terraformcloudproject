# Module compute

Launch Template (Amazon Linux 2023 via paramètre SSM, nginx installé par user_data, IMDSv2, disque gp3 chiffré) et Auto Scaling Group réparti sur les sous-réseaux privés. Health check de type ELB et scaling par suivi de cible (CPU à 50 %).

## Variables
| Nom | Type | Défaut | Description |
|---|---|---|---|
| name_prefix | string | - | Préfixe des ressources |
| private_app_subnet_ids | list(string) | - | Sous-réseaux des instances |
| app_security_group_id | string | - | SG des instances |
| instance_profile_name | string | - | Profil IAM (SSM) |
| target_group_arn | string | - | Target group de l'ALB |
| instance_type | string | t3.micro | Type d'instance |
| min_size / max_size / desired_capacity | number | 2 / 4 / 2 | Taille de l'ASG |
| tags | map(string) | {} | Tags supplémentaires |

## Sorties
`asg_name`, `launch_template_id`
