# Infrastructure Terraform du data lake

Les fichiers `.tf` de ce dossier forment un seul module Terraform. Les blocs
peuvent se référencer d'un fichier à l'autre. Terraform déduit l'ordre de
création à partir de ces références.

## Architecture

Ce projet déploie l’infrastructure AWS d’un data lake e-commerce. Les données
sont déposées dans `bronze/`. Les traitements utilisent ensuite `silver/` pour
les données nettoyées et `gold/` pour les données prêtes à analyser. Terraform
crée les préfixes. L’ingestion et les transformations sont à exécuter séparément.

```mermaid
flowchart LR
  pipeline["Rôle IAM pipeline"]
  s3["Amazon S3 · bronze, silver, gold"]
  athena["Amazon Athena · workgroup primary"]
  glue["AWS Glue Data Catalog"]
  results["Amazon S3 · athena-results/"]
  alarm["Amazon CloudWatch · taille du bucket"]
  sns["Amazon SNS · topic d’alerte"]
  budget["AWS Budgets · budget mensuel"]
  email["Email d’alerte"]
  pipeline -.->|Accès aux objets| s3
  pipeline -->|Lance les requêtes| athena
  athena -->|Lit les données| s3
  athena -->|Consulte les métadonnées| glue
  athena -->|Écrit les résultats| results
  s3 -->|Métrique BucketSizeBytes| alarm
  alarm -->|Publie l’alerte| sns
  sns -->|Alerte de stockage| email
  budget -->|Alerte de coût| email
```

- **Déploiement.** Terraform utilise l’identité AWS du terminal pour créer les
  ressources. Une identité autorisée peut ensuite assumer le rôle IAM
  `pipeline` pour accéder aux données et lancer des requêtes.
- **Requêtes.** Glue conserve les métadonnées des tables. Athena lit les objets
  dans S3 et peut écrire ses résultats dans `athena-results/` du même bucket
  si ce préfixe est choisi comme emplacement de sortie.
- **Alertes.** CloudWatch surveille la taille du stockage S3 Standard et
  déclenche une notification SNS quand le seuil est dépassé. L’abonnement SNS
  doit être confirmé par email. AWS Budgets envoie son alerte de coût
  directement par email.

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
