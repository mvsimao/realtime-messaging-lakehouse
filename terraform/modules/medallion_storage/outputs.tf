output "bucket_names" {
  description = "Map of layer key to GCS bucket name."
  value = {
    for k, b in google_storage_bucket.layer : k => b.name
  }
}

output "bucket_urls" {
  description = "Map of layer key to GCS gs:// URI."
  value = {
    for k, b in google_storage_bucket.layer : k => b.url
  }
}
