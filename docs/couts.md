# Coûts

Estimation **indicative** pour la région eu-west-3 (Paris), environnement `dev` allumé en continu. À vérifier avec l'AWS Pricing Calculator avant toute décision.

| Ressource | Coût approximatif / mois |
|---|---|
| NAT Gateway (1) | ~35 $ |
| Application Load Balancer | ~22 $ |
| EC2 t3.micro (2 instances) | ~17 $ |
| RDS MySQL db.t3.micro | ~17 $ |
| Stockage EBS | ~2 $ |
| Adresses IPv4 publiques | ~11 $ |
| **Total** | **~105 $ / mois (~0,14 $ / heure)** |

## Points à retenir

- Les ressources les plus coûteuses sont la **NAT Gateway** et l'**ALB**, facturées même sans trafic.
- L'Auto Scaling Group va de 2 à 4 instances : chaque instance supplémentaire ajoute environ 8 $ / mois, uniquement pendant la montée en charge.
- Une session de test de 2 heures coûte environ **0,30 $** : le projet est conçu pour être déployé puis détruit (`terraform destroy`).

## Optimisations possibles

- Détruire l'environnement quand il n'est pas utilisé.
- Une seule instance EC2 et une seule zone en `dev`.
- Garder une seule NAT (choix actuel) ; en production, une NAT par zone double ce poste.
- Ajouter Infracost dans le pipeline pour afficher le coût estimé dans chaque Pull Request.
