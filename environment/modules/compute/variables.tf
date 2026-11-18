variable "name" {
  type        = string
  description = "Name prefix of the cluster."
}

variable "node_type_id" {
  type        = string
  description = "Instance type of the cluster."
}

variable "custom_tags" {
  type        = map(string)
  description = "Tags for the cluster."
  default     = {}
}
