terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

# S3 = espace de noms global à tout AWS : ce suffixe aléatoire évite les
# collisions de nom de bucket avec d'autres comptes.
resource "random_id" "suffix" {
  byte_length = 3
}

locals {
  bucket_name   = "${var.project_name}-${random_id.suffix.hex}"
  glue_database = replace("${var.project_name}_${random_id.suffix.hex}", "-", "_")
  datalake_tags = merge(var.tags, { DataLake = local.bucket_name })
}
