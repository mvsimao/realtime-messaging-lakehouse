output "dataset_ids" {
  description = "Map of logical dataset keys to provisioned BigQuery dataset IDs."
  value = {
    for k, d in google_bigquery_dataset.this : k => d.dataset_id
  }
}
