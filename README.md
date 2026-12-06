# Infrastructure Terraform du data lake

Les fichiers `.tf` de ce dossier forment un seul module Terraform. Les blocs
peuvent se référencer d'un fichier à l'autre. Terraform déduit l'ordre de
création à partir de ces références.

## Organisation des fichiers

| Fichier | Contenu |
|---|---|
| `main.tf` | Versions des providers, région et identité AWS, suffixe aléatoire, noms et tags partagés. |
| `s3.tf` | Bucket du data lake et objets qui matérialisent les quatre préfixes. |
| `glue.tf` | Base du Glue Data Catalog utilisée par Athena. |
| `iam.tf` | Rôle `pipeline`, politique de confiance et permissions S3, Athena et Glue. |
| `budgets.tf` | Budget mensuel du data lake et notification par email. |
| `cloudwatch.tf` | Alarme sur la taille du bucket S3, envoyée au topic SNS. |
| `sns.tf` | Topic d'alerte, abonnement email et politique autorisant CloudWatch à publier. |
| `variables.tf` | Déclaration des paramètres du projet. |
| `outputs.tf` | Nom du bucket, base Glue, ARN du rôle et région AWS. |
| `terraform.tfvars.example` | Exemple de valeurs à copier dans le fichier local `terraform.tfvars`. |

Athena utilise le workgroup AWS existant `primary`. Ses permissions figurent
dans `iam.tf`.

## Démarrer

```bash
cp -n terraform.tfvars.example terraform.tfvars
# éditer terraform.tfvars : au moins budget_alert_email

terraform init
terraform validate
terraform plan
terraform apply
```
