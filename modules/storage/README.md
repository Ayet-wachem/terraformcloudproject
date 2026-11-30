# Module storage

Bucket S3 d'assets : versioning, chiffrement SSE AES256, blocage de tout accès public, règle de cycle de vie.

## Variables
| Nom | Type | Défaut | Description |
|---|---|---|---|
| name_prefix | string | - | Préfixe du bucket |
| force_destroy | bool | false | Autorise la suppression d'un bucket non vide |

## Sortie
`bucket_name`
