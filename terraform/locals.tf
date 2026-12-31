locals {
  common_labels = {
    environment = var.environment
    managed_by  = "terraform"
    cost_center = var.cost_center
    workload    = "realtime-messaging-lakehouse"
  }

  medallion_layers = {
    bronze = {
      storage_class     = "STANDARD"
      versioning        = false
      force_destroy     = var.environment == "dev"
      nearline_age_days = 90
    }
    silver = {
      storage_class     = "STANDARD"
      versioning        = true
      force_destroy     = var.environment == "dev"
      nearline_age_days = null
    }
    gold = {
      storage_class     = "STANDARD"
      versioning        = true
      force_destroy     = var.environment == "dev"
      nearline_age_days = null
    }
  }

  bigquery_datasets = {
    messaging_analytics = {
      friendly_name = "Omnichannel Messaging Analytics"
      description   = "Curated Gold layer tables and views for conversational analytics and bot KPIs."
      domain        = "conversational_ai"
    }
    messaging_governance = {
      friendly_name = "Messaging Data Governance & Auditing"
      description   = "Audit trails, data quality test metrics, and pipeline execution logs."
      domain        = "governance"
    }
  }

  pipeline_project_roles = toset([
    "roles/pubsub.subscriber",
    "roles/pubsub.publisher",
    "roles/bigquery.dataEditor",
    "roles/bigquery.jobUser",
  ])
}
