variable "region" {
  description = "BigQuery dataset location."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "datasets" {
  description = "Map of BigQuery datasets to provision."
  type = map(object({
    friendly_name = string
    description   = string
    domain        = string
  }))
}

variable "common_labels" {
  description = "Common FinOps and governance labels."
  type        = map(string)
  default     = {}
}
