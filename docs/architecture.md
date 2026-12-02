# Architecture

![Architecture AWS](architecture_detaillee.png)

## Vue d'ensemble

- **Région** : eu-west-3 (Paris), **VPC** `10.20.0.0/16` sur 2 zones de disponibilité (A et B).
- **Trois niveaux de sous-réseaux** par zone : public, privé app, privé DB.
- **Flux** : Visiteurs → Internet Gateway → ALB → instances EC2 nginx (Auto Scaling Group) → RDS MySQL.
- **Services associés** : S3 (assets et state Terraform), rôle IAM d'instance, Systems Manager (accès sans SSH), Secrets Manager (mot de passe RDS).
- **Pipeline** : GitHub → GitHub Actions (OIDC) → Terraform, pour les environnements `dev`, `test` et `prod`.

## Composants

| Composant | Rôle | Détails |
|---|---|---|
| Internet Gateway | Entrée / sortie Internet du VPC | sous-réseaux publics routés vers l'IGW |
| ALB | Répartit le trafic HTTP | écoute sur le port 80, contrôle de santé sur `/` |
| NAT Gateway | Sortie Internet des instances privées | une seule, en zone A |
| Auto Scaling Group | Maintient 2 à 4 instances EC2 | cible de CPU à 50 %, contrôle de santé ELB |
| EC2 (nginx) | Sert l'application | Amazon Linux 2023, t3.micro, IMDSv2, disque chiffré |
| RDS MySQL 8.4 | Base de données | db.t3.micro, privée, chiffrée, une instance en zone A |
| S3 assets | Stockage de fichiers | versioning, chiffrement, accès public bloqué |
| S3 tfstate | State Terraform | verrouillage par fichier, une clé par environnement |
| Secrets Manager | Mot de passe RDS | généré et géré par AWS |
| SSM + rôle IAM | Accès aux instances | sans SSH |

## Schéma (Mermaid)

```mermaid
flowchart TB
  U[Visiteurs] -->|HTTP 80| IGW[Internet Gateway]
  subgraph AWS[AWS eu-west-3]
    subgraph VPC[VPC 10.20.0.0/16]
      IGW --> ALB[ALB]
      subgraph PUB[Sous-réseaux publics]
        ALB
        NAT[NAT Gateway]
      end
      subgraph APP[Sous-réseaux privés app]
        ASG[Auto Scaling Group : EC2 nginx, 2 à 4]
      end
      subgraph DB[Sous-réseaux privés DB]
        RDS[(RDS MySQL 8.4)]
      end
      ALB -->|80| ASG
      ASG -->|3306| RDS
      ASG -.->|sortie| NAT
    end
    S3A[S3 assets]
    SSM[SSM]
    IAM[Rôle IAM]
    SEC[Secrets Manager]
    TFS[S3 tfstate]
  end
  ASG -.-> S3A
  ASG -.-> SSM
  ASG -.-> IAM
  RDS -.-> SEC
```

## Pipeline CI/CD

```mermaid
flowchart LR
  GH[GitHub : Pull Request] --> Q[fmt + validate]
  GH --> T[Trivy]
  Q --> P[plan commenté dans la PR]
  T --> P
  P --> M[merge dans main]
  M --> A[apply manuel : dev, test ou prod]
```

## Choix d'architecture

- **ALB + Auto Scaling + RDS** : architecture classique en trois niveaux, demandée par le sujet, simple à expliquer et à tester.
- **Deux zones** : l'ALB exige au moins deux zones, et le service continue si une instance ou une zone d'application tombe.
- **Une seule NAT et un seul RDS** : choix de coût pour le projet. Voir `securite.md` pour les limites et `couts.md` pour l'impact.
- **Alternatives écartées** : ECS Fargate, EKS et serverless auraient sorti le projet du périmètre demandé (ALB + ASG).
