# ---------------------------------------------------------------------------
# IAM — rôle dédié au projet, en moindre privilège. Séparé de main.tf pour
# isoler la partie gouvernance/sécurité du reste de l'infrastructure.
# ---------------------------------------------------------------------------

# L'ARN se terminant par :root désigne le compte AWS. Le compte peut
# déléguer sts:AssumeRole sur ce rôle à ses identités IAM.
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }
}

# Le rôle utilise le JSON de confiance généré par le bloc data ci-dessus.
resource "aws_iam_role" "pipeline" {
  name               = "${local.bucket_name}-pipeline"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = var.tags
}

locals {
  pipeline_s3_prefixes = ["bronze/*", "silver/*", "gold/*", "athena-results/*"]
  glue_catalog_arn     = "arn:aws:glue:${var.aws_region}:${data.aws_caller_identity.current.account_id}:catalog"
}

data "aws_iam_policy_document" "pipeline" {
  # ListBucket s'applique au bucket. La condition limite les préfixes listés.
  statement {
    sid       = "ListDataLakePrefixes"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.datalake.arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = local.pipeline_s3_prefixes
    }
  }

  statement {
    sid       = "ReadDataLakeBucketLocation"
    actions   = ["s3:GetBucketLocation"]
    resources = [aws_s3_bucket.datalake.arn]
  }

  # Les opérations sur les objets ciblent les ARN de leurs préfixes.
  statement {
    sid     = "ManageDataLakeObjects"
    actions = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = [
      for prefix in local.pipeline_s3_prefixes : "${aws_s3_bucket.datalake.arn}/${prefix}"
    ]
  }

  statement {
    sid = "QueryAthenaPrimary"
    actions = [
      "athena:StartQueryExecution",
      "athena:GetQueryExecution",
      "athena:GetQueryResults",
      "athena:StopQueryExecution",
      "athena:GetWorkGroup",
    ]
    resources = ["arn:aws:athena:${var.aws_region}:${data.aws_caller_identity.current.account_id}:workgroup/primary"]
  }

  statement {
    sid     = "ReadDataLakeDatabase"
    actions = ["glue:GetDatabase"]
    resources = [
      local.glue_catalog_arn,
      aws_glue_catalog_database.datalake.arn,
    ]
  }

  # Glue vérifie aussi les autorisations sur les parents de chaque table.
  statement {
    sid = "ManageDataLakeTables"
    actions = [
      "glue:GetTable",
      "glue:CreateTable",
      "glue:UpdateTable",
      "glue:DeleteTable",
    ]
    resources = [
      local.glue_catalog_arn,
      aws_glue_catalog_database.datalake.arn,
      "arn:aws:glue:${var.aws_region}:${data.aws_caller_identity.current.account_id}:table/${aws_glue_catalog_database.datalake.name}/*",
    ]
  }
}

# Cette politique de permissions est intégrée directement au rôle.
resource "aws_iam_role_policy" "pipeline" {
  name   = "datalake-access"
  role   = aws_iam_role.pipeline.name
  policy = data.aws_iam_policy_document.pipeline.json
}
