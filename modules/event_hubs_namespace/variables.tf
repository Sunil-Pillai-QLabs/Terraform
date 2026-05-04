variable "name" {
  description = "Event Hubs namespace name."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "sku" {
  description = "Event Hubs namespace SKU."
  type        = string
  default     = "Standard"
}

variable "capacity" {
  description = "Throughput units or processing units depending on SKU."
  type        = number
  default     = 1
}

variable "default_tags" {
  description = "Default organizational tags."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}
}
