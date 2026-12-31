terraform {
  required_version = ">= 1.7.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.15"
    }
  }

  # Production remote state backend (uncomment when deploying to a live GCP project)
  # backend "gcs" {
  #   bucket = "your-project-id-tfstate"
  #   prefix = "realtime-messaging-lakehouse"
  # }
}
