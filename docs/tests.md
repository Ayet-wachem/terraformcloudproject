# Tests

Tests réalisés sur l'environnement `dev` (région eu-west-3). Les résultats ci-dessous viennent des transcriptions PowerShell conservées dans `docs/tests-dev.txt`, `docs/test-panne.txt` et `docs/test-panne-2.txt`.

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

**Objectif :** vérifier que le site reste disponible quand une instance tombe, et que l'Auto Scaling Group la remplace automatiquement.

**Méthode :** enregistrée dans `docs/test-panne-2.txt` (transcription PowerShell, 02/12/2026).

1. État initial : 2 instances `InService` et `Healthy`, une par zone (`eu-west-3a` et `eu-west-3b`). 10 requêtes HTTP alternent entre les deux instances (`10.20.12.199` et `10.20.11.156`).
2. Panne : suppression de l'instance de la zone `eu-west-3b` (`i-03ae0cc22d988daf6`) avec `aws ec2 terminate-instances`.
3. Pendant et après la panne : 60 requêtes HTTP, une toutes les 3 secondes, horodatées.
4. Vérification de l'ASG avec `aws autoscaling describe-auto-scaling-groups`.

**Résultats :**

| Moment | Observation |
|---|---|
| 11:12:35 à 11:12:53 | 3 erreurs sur 60 requêtes (une erreur 502 de l'ALB, puis deux délais dépassés) : le temps que l'ALB retire l'instance supprimée |
| 11:12:38 à 11:14:05 | le site répond, uniquement depuis l'instance restante (`10.20.11.156`, zone 3a) |
| 11:14:08 | une nouvelle instance (`10.20.12.41`) répond : les deux instances alternent de nouveau |
| Après le test | l'ASG contient une nouvelle instance `i-02b59be2a9fd701e5` en zone `eu-west-3b`, `InService` et `Healthy`, à côté de l'instance d'origine `i-0aae9d20f82bc5e2b` (zone 3a). L'instance supprimée apparaît en `Terminating` |

Bilan des 60 requêtes : 57 réponses, 3 erreurs, toutes pendant les 20 premières secondes. Aucune interruption ensuite.

**Conclusion :** la panne d'une instance n'interrompt pas le site, hormis une brève perturbation initiale. L'ASG détecte la perte et recrée l'instance dans la même zone en environ 1 min 30, sans intervention manuelle. Ce comportement justifie le minimum de 2 instances sur 2 zones.

**Limites :** ce test ne couvre pas la panne d'une zone entière, ni celle de la NAT ou de la base RDS, qui sont uniquement en zone A (voir `securite.md`). Les tableaux de l'ASG ne sont pas enregistrés dans la transcription : ils ont été relevés à l'écran pendant le test.

## 4. Tests automatiques du pipeline

À chaque Pull Request, GitHub Actions exécute `terraform fmt`, `terraform validate`, l'analyse **Trivy** (sécurité de l'infrastructure) puis `terraform plan`, commenté dans la PR. Voir `securite.md` pour le détail de Trivy.