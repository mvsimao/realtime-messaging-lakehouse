resource "google_pubsub_topic" "dead_letter" {
  name = "omnichannel-messaging-dlq-${var.environment}"

  labels = merge(var.common_labels, {
    role = "dlq"
  })
}

resource "google_pubsub_topic" "events" {
  name = "omnichannel-messaging-events-${var.environment}"

  labels = merge(var.common_labels, {
    role = "ingestion"
  })
}

resource "google_pubsub_subscription" "streaming" {
  name  = "sub-omnichannel-pyspark-stream-${var.environment}"
  topic = google_pubsub_topic.events.name

  ack_deadline_seconds       = var.ack_deadline_seconds
  retain_acked_messages      = false
  message_retention_duration = var.message_retention_duration

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dead_letter.id
    max_delivery_attempts = var.max_delivery_attempts
  }

  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "600s"
  }

  labels = merge(var.common_labels, {
    role = "streaming_consumer"
  })
}
