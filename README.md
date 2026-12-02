# Projet Terraform 5 : infrastructure AWS modulaire avec CI/CD

Infrastructure AWS (région eu-west-3) décrite en Terraform, découpée en modules réutilisables, déployée dans 3 environnements (dev, test, prod) via un pipeline GitHub Actions authentifié par OIDC (aucune clé AWS stockée).

Architecture détaillée : [docs/architecture.md](docs/architecture.md)

## Structure
@'

## Variables d'environnement (principales)
| Variable | dev | test | prod |
|---|---|---|---|
| instance_type | t3.micro | à adapter | à adapter |
| db_multi_az | false | à adapter | recommandé true |
| db_skip_final_snapshot | true | à adapter | false |

Sorties : `vpc_id`, `alb_dns_name`, `asg_name`, `assets_bucket_name`, `db_endpoint`, `db_secret_arn`, ids de sous-réseaux.

## Procédure CI/CD
1. Créer une branche et modifier `modules/**` ou `environments/**`.
2. Ouvrir une Pull Request : le workflow lance `fmt -check`, `validate` (3 environnements) puis `plan` (commenté dans la PR).
3. Relire le plan, faire valider, fusionner dans `main`.
4. Déploiement : Actions > Terraform > *Run workflow* sur `main`, choisir l'environnement. L'apply passe par l'environnement GitHub (validation manuelle requise pour test et prod).

## Coûts et limites
- Environnement dev allumé en continu : environ 0,14 USD/heure (voir [docs/couts.md](docs/couts.md)). Toujours `destroy` après les tests.
- Pas de HTTPS (certificat ACM et domaine nécessaires).
- Une seule NAT Gateway (économie, mais point de défaillance unique).
- Prod : jamais déployée dans le cadre du projet (plan uniquement).

## Dépannage
| Symptôme | Cause / solution |
|---|---|
| `AccessDenied` à l'init ou au plan | Mauvais profil AWS : `aws sts get-caller-identity` |
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | Le `sub` OIDC ne correspond pas au repo : vérifier `github_repo` dans `bootstrap/github-oidc.tf` |
| Création de l'ASG en échec au premier apply | Propagation du service-linked role : attendre 1 à 2 min et relancer l'apply |
| Cibles `unhealthy` au début | nginx s'installe : attendre quelques minutes |
| Workflow non déclenché | Le filtre `paths` ignore les changements hors `modules/`, `environments/`, `.github/workflows/` |
