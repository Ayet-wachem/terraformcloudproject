# Module database

RDS MySQL 8.4 dans les sous-réseaux privés DB : non public, stockage chiffré, mot de passe administrateur géré par **AWS Secrets Manager** (jamais dans le code ni dans le state en clair).

## Variables
| Nom | Type | Défaut | Description |
|---|---|---|---|
| name_prefix | string | - | Préfixe des ressources |
| private_db_subnet_ids | list(string) | - | Sous-réseaux DB |
| db_security_group_id | string | - | SG de la base |
| engine_version | string | "8.4" | Version MySQL |
| parameter_group_family | string | "mysql8.4" | Famille de paramètres |
| instance_class | string | db.t3.micro | Classe d'instance |
| allocated_storage | number | 20 | Stockage (Go) |
| db_name / db_username | string | appdb / dbadmin | Base et utilisateur admin |
| multi_az | bool | false | Haute disponibilité |
| backup_retention_period | number | 1 | Jours de sauvegarde |
| skip_final_snapshot | bool | true | Pas de snapshot final (dev) |
| deletion_protection | bool | false | Protection contre la suppression |

## Sorties
`db_endpoint`, `db_port`, `master_secret_arn`
