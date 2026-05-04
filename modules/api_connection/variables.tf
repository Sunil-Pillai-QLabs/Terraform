variable "name" {
  description = "API Connection name."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "managed_api_id" {
  description = "Managed API ID for the connector type."
  type        = string
}

variable "display_name" {
  description = "Display name for the API connection."
  type        = string
}

variable "parameter_values" {
  description = "Connection parameter values."
  type        = map(string)
  default     = {}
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
