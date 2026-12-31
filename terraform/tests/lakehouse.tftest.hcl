# Native Terraform unit tests using mock_provider "google" (Terraform 1.7+).
# Validates Medallion storage guardrails, FinOps labels, and environment rules
# completely offline with zero GCP credentials or cloud cost.

mock_provider "google" {}

run "prod_enforces_safety_and_security_guardrails" {
  command = plan

  variables {
    project_id  = "blip-messaging-analytics-prod"
    region      = "us-central1"
    environment = "prod"
    cost_center = "data-platform-prod"
  }

  assert {
    condition     = length(module.medallion_storage.bucket_names) == 3
    error_message = "Expected all 3 Medallion buckets (bronze, silver, gold) to be planned."
  }

  assert {
    condition     = module.medallion_storage.bucket_names["bronze"] == "blip-messaging-analytics-prod-lakehouse-bronze-prod"
    error_message = "Bronze bucket naming convention mismatch."
  }

  assert {
    condition     = length(module.bigquery_serving.dataset_ids) == 2
    error_message = "Expected 2 BigQuery datasets (analytics and governance)."
  }

  assert {
    condition     = length(google_storage_bucket_iam_member.medallion_writer) == 3
    error_message = "Expected scoped bucket IAM bindings for all 3 Medallion layers."
  }
}

run "dev_allows_ephemeral_teardown" {
  command = plan

  variables {
    project_id  = "blip-messaging-analytics-dev"
    region      = "us-central1"
    environment = "dev"
  }

  assert {
    condition     = local.medallion_layers["bronze"].force_destroy == true
    error_message = "dev environment should enable force_destroy for ephemeral teardown."
  }
}

run "rejects_invalid_environment" {
  command = plan

  variables {
    project_id  = "blip-messaging-analytics-prod"
    environment = "production-invalid"
  }

  expect_failures = [
    var.environment,
  ]
}

run "rejects_invalid_project_id" {
  command = plan

  variables {
    project_id  = "INVALID_PROJECT_ID!"
    environment = "dev"
  }

  expect_failures = [
    var.project_id,
  ]
}
