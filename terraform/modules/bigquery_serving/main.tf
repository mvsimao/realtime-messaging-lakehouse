resource "google_bigquery_dataset" "this" {
  for_each = var.datasets

  dataset_id                  = "${each.key}_${var.environment}"
  friendly_name               = each.value.friendly_name
  description                 = each.value.description
  location                    = var.region
  default_table_expiration_ms = null
  delete_contents_on_destroy  = var.environment == "dev"

  labels = merge(var.common_labels, {
    domain = each.value.domain
  })
}
