# Tests

Tests réalisés sur l'environnement `dev` (région eu-west-3). Les résultats ci-dessous viennent des transcriptions PowerShell conservées dans `docs/tests-dev.txt` et `docs/test-panne.txt`.

## 1. Répartition de charge (ALB)

**Objectif :** vérifier que l'ALB répartit les requêtes entre les deux instances de l'Auto Scaling Group.

**Méthode :** 30 requêtes HTTP successives (une toutes les 2 secondes) vers le DNS de l'ALB. La page nginx affiche le nom de l'instance qui répond (`Host: ...`).

```powershell
1..30 | ForEach-Object {
  try { $r = Invoke-WebRequest -UseBasicParsing "http://$url" -TimeoutSec 5; [regex]::Match($r.Content, 'Host: [^<]+').Value } catch { "erreur" }
  Start-Sleep 2
}
```

**Résultat :** les 30 requêtes ont reçu une réponse, aucune erreur. Les réponses alternent strictement entre deux instances :

| Instance | Adresse privée | Réponses |
|---|---|---|
| 1 | 10.20.12.57 | 15 |
| 2 | 10.20.11.209 | 15 |

**Conclusion :** l'ALB répartit le trafic de façon égale entre deux instances situées dans deux sous-réseaux privés différents. Les instances ne sont pas exposées directement : le trafic passe par l'ALB.

## 2. Isolation de la base de données (RDS)

**Objectif :** vérifier que la base MySQL n'est pas accessible depuis Internet.

**Méthode :** test de connexion TCP vers le port 3306 de la base, depuis le poste de développement (hors du VPC).

```powershell
$db = (terraform output -raw db_endpoint) -replace ':.*',''
Test-NetConnection $db -Port 3306 | Select-Object ComputerName, TcpTestSucceeded
```

**Résultat :** le nom de la base se résout vers une adresse privée (`10.20.22.205`), et la connexion échoue (`TcpTestSucceeded` : False).

**Conclusion :** résultat attendu. La base est privée et son groupe de sécurité n'accepte le port 3306 que depuis le groupe des instances applicatives.

## 3. Panne d'une instance (auto-réparation)

**Objectif :** vérifier que l'Auto Scaling Group remplace une instance supprimée.

**Statut :** à compléter. Les extraits conservés ne montrent pas l'étape de panne ni la récupération : les requêtes `describe-instances` et `describe-auto-scaling-groups` lancées après la manipulation ne renvoient aucune ligne. Aucun résultat n'est donc affirmé ici.

À renseigner à partir de `docs/test-panne.txt` ou d'un nouveau test :

| Étape | Commande | Résultat observé |
|---|---|---|
| Instances avant la panne | `aws autoscaling describe-auto-scaling-groups ...` | à compléter |
| Arrêt ou suppression d'une instance | `aws ec2 terminate-instances ...` | à compléter |
| Site toujours accessible via l'ALB | requêtes HTTP en boucle | à compléter |
| Nouvelle instance créée par l'ASG | `describe-auto-scaling-groups` | à compléter |

## 4. Tests automatiques du pipeline

À chaque Pull Request, GitHub Actions exécute `terraform fmt`, `terraform validate`, l'analyse **Trivy** (sécurité de l'infrastructure) puis `terraform plan`, commenté dans la PR. Voir `securite.md` pour le détail de Trivy.
