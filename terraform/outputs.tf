output "bucket_names" {
  description = "Map of Medallion layer names (bronze, silver, gold) to their GCS bucket names."
  value       = module.medallion_storage.bucket_names
}

output "bronze_bucket_name" {
  description = "GCS bucket name for Bronze raw layer."
  value       = module.medallion_storage.bucket_names["bronze"]
}

output "silver_bucket_name" {
  description = "GCS bucket name for Silver sanitized layer."
  value       = module.medallion_storage.bucket_names["silver"]
}

output "gold_bucket_name" {
  description = "GCS bucket name for Gold analytics layer."
  value       = module.medallion_storage.bucket_names["gold"]
}

output "pubsub_topic_id" {
  description = "Google Cloud Pub/Sub topic ID for messaging event ingestion."
  value       = module.pubsub_ingestion.events_topic_id
}

output "pubsub_dlq_topic_id" {
  description = "Google Cloud Pub/Sub Dead-Letter Queue topic ID."
  value       = module.pubsub_ingestion.dlq_topic_id
}

output "pubsub_subscription_id" {
  description = "Subscription ID for real-time PySpark streaming consumers."
  value       = module.pubsub_ingestion.streaming_subscription_id
}

output "bigquery_dataset_ids" {
  description = "Map of logical dataset names to provisioned BigQuery dataset IDs."
  value       = module.bigquery_serving.dataset_ids
}

output "service_account_email" {
  description = "Email of the provisioned Data Engineering pipeline service account."
  value       = google_service_account.lakehouse_sa.email
}
