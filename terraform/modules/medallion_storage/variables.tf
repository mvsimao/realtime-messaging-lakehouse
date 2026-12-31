variable "project_id" {
  description = "GCP Project ID."
  type        = string
}

variable "region" {
  description = "GCP region for GCS buckets."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "layers" {
  description = "Map of Medallion lakehouse storage layers and their retention/versioning settings."
  type = map(object({
    storage_class     = string
    versioning        = bool
    force_destroy     = bool
    nearline_age_days = optional(number)
  }))
}

variable "common_labels" {
  description = "Common FinOps and governance labels applied to all buckets."
  type        = map(string)
  default     = {}
}
