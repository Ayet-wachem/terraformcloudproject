# Module network

Crée le réseau : VPC, 2 AZ, 6 sous-réseaux (2 publics, 2 privés app, 2 privés DB), Internet Gateway, NAT Gateway (unique, pour limiter le coût) et tables de routage. Les sous-réseaux DB n'ont **aucune route vers Internet**.

## Variables
| Nom | Type | Défaut | Description |
|---|---|---|---|
| name_prefix | string | - | Préfixe des ressources (`<projet>-<env>`) |
| vpc_cidr | string | - | CIDR du VPC (validé) |
| azs | list(string) | - | Zones de disponibilité (2 minimum) |
| public_subnet_cidrs | list(string) | - | CIDR des sous-réseaux publics |
| private_app_subnet_cidrs | list(string) | - | CIDR des sous-réseaux applicatifs |
| private_db_subnet_cidrs | list(string) | - | CIDR des sous-réseaux base de données |
| enable_nat_gateway | bool | true | Crée la NAT Gateway |

## Sorties
`vpc_id`, `public_subnet_ids`, `private_app_subnet_ids`, `private_db_subnet_ids`

## Exemple
```hcl
module "network" {
  source                   = "../../modules/network"
  name_prefix              = "cloud5-dev"
  vpc_cidr                 = "10.20.0.0/16"
  azs                      = ["eu-west-3a", "eu-west-3b"]
  public_subnet_cidrs      = ["10.20.0.0/24", "10.20.1.0/24"]
  private_app_subnet_cidrs = ["10.20.10.0/24", "10.20.11.0/24"]
  private_db_subnet_cidrs  = ["10.20.20.0/24", "10.20.21.0/24"]
}
```
