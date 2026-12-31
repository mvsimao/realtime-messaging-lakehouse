output "events_topic_id" {
  description = "Primary Pub/Sub events topic ID."
  value       = google_pubsub_topic.events.id
}

output "dlq_topic_id" {
  description = "Dead-Letter Queue Pub/Sub topic ID."
  value       = google_pubsub_topic.dead_letter.id
}

output "streaming_subscription_id" {
  description = "Streaming consumer Pub/Sub subscription ID."
  value       = google_pubsub_subscription.streaming.id
}
