# Module security

Crée la chaîne de Security Groups et le rôle IAM des instances.

Internet -> **ALB** (80/443) -> **App** (80 depuis le SG de l'ALB uniquement) -> **DB** (3306 depuis le SG App uniquement, sans règle sortante).

Le rôle IAM porte `AmazonSSMManagedInstanceCore` : accès aux instances via SSM Session Manager, **sans SSH ni port 22**.

## Variables
| Nom | Type | Défaut | Description |
|---|---|---|---|
| name_prefix | string | - | Préfixe des ressources |
| vpc_id | string | - | VPC cible |
| db_port | number | 3306 | Port de la base |

## Sorties
`alb_security_group_id`, `app_security_group_id`, `db_security_group_id`, `instance_profile_name`
