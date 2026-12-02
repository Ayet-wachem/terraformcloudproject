# Sécurité

Ce document décrit les mesures de sécurité de l'infrastructure (Terraform) et du pipeline CI/CD.

## 1. Réseau

- VPC `10.20.0.0/16` sur 2 zones de disponibilité, avec 3 niveaux de sous-réseaux : **public**, **privé app**, **privé DB**.
- Seuls l'ALB et la NAT Gateway sont dans les sous-réseaux publics.
- Les instances EC2 sont dans les sous-réseaux privés ; elles sortent vers Internet uniquement par la NAT (installation de nginx).
- Les sous-réseaux de base de données n'ont **aucune route vers Internet**.

## 2. Groupes de sécurité (chaîne de confiance)

| Groupe | Entrée autorisée | Remarque |
|---|---|---|
| ALB | 80 depuis Internet | seul point d'entrée public |
| App (EC2) | 80 depuis le groupe de l'ALB uniquement | pas d'accès direct depuis Internet |
| DB (RDS) | 3306 depuis le groupe App uniquement | aucune sortie, non publique |

## 3. Calcul et accès

- Pas de SSH : l'accès aux instances se fait par **AWS Systems Manager (SSM)** via un rôle IAM d'instance.
- **IMDSv2** exigé sur les instances.
- Volumes EBS (gp3) chiffrés.

## 4. Données

- **RDS MySQL 8.4** : non publique, stockage chiffré, mot de passe administrateur généré et stocké par **AWS Secrets Manager** (`manage_master_user_password`) : aucun mot de passe dans le code ni dans le state lisible par l'équipe.
- **S3 (assets)** : versioning, chiffrement SSE (AES256), blocage de tout accès public, règle de cycle de vie.
- **S3 (backend Terraform)** : bucket dédié pour le state, verrouillage par fichier (`use_lockfile`), une clé de state par environnement.

## 5. CI/CD

- Authentification GitHub → AWS par **OIDC** : aucune clé d'accès longue durée dans GitHub.
- Deux rôles distincts : **plan** (lecture seule) et **apply** (écriture).
- Le `apply` n'est lancé que manuellement (`workflow_dispatch`) depuis la branche `main`, sur un *environment* GitHub.
- Sur chaque Pull Request : `terraform fmt`, `validate`, **Trivy**, puis `plan` commenté dans la PR.
- Aucun secret dans le dépôt ; des fichiers `terraform.tfvars.example` sont fournis à la place.

## 6. Analyse Trivy (sécurité de l'infrastructure as code)

Trivy (`scan-type: config`) analyse les fichiers Terraform à chaque Pull Request. Il est **bloquant** (`exit-code: 1`) sur les alertes HIGH et CRITICAL. Premier scan : 7 alertes, 2 corrigées et 5 justifiées dans `.trivyignore`.

| Règle | Gravité | Décision | Justification |
|---|---|---|---|
| AWS-0052 | HIGH | Corrigée | `drop_invalid_header_fields = true` sur l'ALB |
| AWS-0164 | HIGH | Corrigée | `map_public_ip_on_launch = false` : l'ALB et la NAT ont leurs propres IP |
| AWS-0053 | HIGH | Justifiée | l'ALB public est le point d'entrée voulu du site |
| AWS-0054 | CRITICAL | Justifiée | listener HTTP : pas de nom de domaine, donc pas de certificat ACM |
| AWS-0104 | CRITICAL | Justifiée | les instances sortent via la NAT pour installer nginx |
| AWS-0132 (×2) | HIGH | Justifiée | S3 chiffré en SSE-S3 (AES256) ; une clé KMS ajouterait coût et complexité |

**Pourquoi Trivy et pas SonarQube :** le dépôt est de l'infrastructure as code. Trivy vérifie directement les mauvaises configurations cloud, sans serveur supplémentaire. SonarQube vise surtout la qualité du code applicatif.

## 7. Limites et améliorations possibles

- HTTP uniquement : ajouter un nom de domaine, un certificat ACM et un listener HTTPS (avec redirection du 80).
- Le rôle `apply` a de larges droits : le restreindre aux services réellement utilisés.
- NAT et RDS dans une seule zone : une NAT par zone et RDS Multi-AZ pour une vraie haute disponibilité.
- Ajouter un WAF, des alarmes CloudWatch et une rotation des secrets.
