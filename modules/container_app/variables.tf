variable "name" {
  description = "Container App name."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "container_app_environment_id" {
  description = "Container Apps Environment ID."
  type        = string
}

variable "revision_mode" {
  description = "Revision mode (Single or Multiple)."
  type        = string
  default     = "Single"
}

variable "container_name" {
  description = "Container logical name."
  type        = string
}

variable "container_image" {
  description = "Container image reference."
  type        = string
}

variable "cpu" {
  description = "Container CPU allocation."
  type        = number
  default     = 0.25
}

variable "memory" {
  description = "Container memory allocation."
  type        = string
  default     = "0.5Gi"
}

variable "ingress_external_enabled" {
  description = "Expose ingress publicly."
  type        = bool
  default     = true
}

variable "target_port" {
  description = "Container listening port."
  type        = number
  default     = 80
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
