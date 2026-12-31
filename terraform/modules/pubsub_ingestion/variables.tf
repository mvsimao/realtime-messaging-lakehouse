variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "ack_deadline_seconds" {
  description = "Pub/Sub acknowledgement deadline in seconds."
  type        = number
  default     = 60
}

variable "message_retention_duration" {
  description = "Duration to retain unacknowledged messages (default 7 days)."
  type        = string
  default     = "604800s"
}

variable "max_delivery_attempts" {
  description = "Maximum delivery attempts before routing to the Dead-Letter Queue."
  type        = number
  default     = 5
}

variable "common_labels" {
  description = "Common FinOps and governance labels."
  type        = map(string)
  default     = {}
}
