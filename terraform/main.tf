provider "google" {
  project = var.project_id
  region  = var.region
}

module "medallion_storage" {
  source = "./modules/medallion_storage"

  project_id    = var.project_id
  region        = var.region
  environment   = var.environment
  layers        = local.medallion_layers
  common_labels = local.common_labels
}

module "pubsub_ingestion" {
  source = "./modules/pubsub_ingestion"

  environment   = var.environment
  common_labels = local.common_labels
}

module "bigquery_serving" {
  source = "./modules/bigquery_serving"

  region        = var.region
  environment   = var.environment
  datasets      = local.bigquery_datasets
  common_labels = local.common_labels
}
