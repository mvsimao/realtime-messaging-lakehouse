# Dedicated Service Account for Lakehouse Ingestion & Processing
resource "google_service_account" "lakehouse_sa" {
  account_id   = "sa-lakehouse-pipeline-${var.environment}"
  display_name = "Lakehouse Data Engineering Service Account"
  description  = "Identity used by PySpark, Pub/Sub, and Dataproc workloads to access GCS and BigQuery."
}

# Scoped bucket-level object access across Medallion layers (for_each)
resource "google_storage_bucket_iam_member" "medallion_writer" {
  for_each = module.medallion_storage.bucket_names

  bucket = each.value
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${google_service_account.lakehouse_sa.email}"
}

# Scoped project-level roles for Pub/Sub and BigQuery execution (for_each)
resource "google_project_iam_member" "pipeline_roles" {
  for_each = local.pipeline_project_roles

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.lakehouse_sa.email}"
}
