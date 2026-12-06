# Athena utilise cette base avec son workgroup primary.
resource "aws_glue_catalog_database" "datalake" {
  name = local.glue_database
  tags = local.datalake_tags
}
