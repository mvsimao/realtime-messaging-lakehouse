resource "google_storage_bucket" "layer" {
  for_each = var.layers

  name                        = "${var.project_id}-lakehouse-${each.key}-${var.environment}"
  location                    = var.region
  storage_class               = each.value.storage_class
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = each.value.force_destroy

  versioning {
    enabled = each.value.versioning
  }

  dynamic "lifecycle_rule" {
    for_each = each.value.nearline_age_days != null ? [each.value.nearline_age_days] : []

    content {
      condition {
        age = lifecycle_rule.value
      }
      action {
        type          = "SetStorageClass"
        storage_class = "NEARLINE"
      }
    }
  }

  labels = merge(var.common_labels, {
    layer = each.key
  })
}
