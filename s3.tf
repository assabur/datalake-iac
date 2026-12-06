# S3 : force_destroy permet de supprimer les données de l'exercice avec le bucket.
resource "aws_s3_bucket" "datalake" {
  bucket        = local.bucket_name
  force_destroy = true
  tags          = local.datalake_tags
}

# Les objets vides rendent les préfixes visibles avant l'ingestion.
resource "aws_s3_object" "zones" {
  for_each = toset(["bronze/", "silver/", "gold/", "athena-results/"])

  bucket  = aws_s3_bucket.datalake.id
  key     = each.value
  content = ""
  tags    = local.datalake_tags
}
