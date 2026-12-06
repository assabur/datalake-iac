variable "project_name" {
  description = "Préfixe utilisé pour nommer toutes les ressources du projet"
  type        = string
  default     = "data-lake-ecommerce"
}

variable "aws_region" {
  description = "Région AWS de déploiement (choisissez celle la plus proche de vous)"
  type        = string
  default     = "eu-west-3"
}

variable "budget_limit_usd" {
  description = "Seuil de l'alerte AWS Budgets (en dollars)"
  type        = number
  default     = 20
}

variable "budget_alert_email" {
  description = "Email qui reçoit l'alerte de dépassement de budget"
  type        = string
}

variable "bucket_size_alarm_threshold_bytes" {
  description = "Seuil en octets pour l'alarme de stockage S3 Standard"
  type        = number
  default     = 1073741824 # 1 Gio
}

variable "tags" {
  description = "Tags appliqués à toutes les ressources"
  type        = map(string)
  default = {
    Project = "data-engineering-advanced-datalake-ecommerce"
  }
}
