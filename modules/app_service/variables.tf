variable "name" {
  description = "App Service name."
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

variable "service_plan_id" {
  description = "App Service Plan ID."
  type        = string
}

variable "https_only" {
  description = "Enforce HTTPS only."
  type        = bool
  default     = true
}

variable "always_on" {
  description = "Enable Always On."
  type        = bool
  default     = false
}

variable "app_settings" {
  description = "Application settings map."
  type        = map(string)
  default     = {}
}

variable "application_insights_instrumentation_key" {
  description = "Optional Application Insights instrumentation key to auto-wire monitoring settings."
  type        = string
  default     = null
  sensitive   = true
}

variable "application_insights_connection_string" {
  description = "Optional Application Insights connection string to auto-wire monitoring settings."
  type        = string
  default     = null
  sensitive   = true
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
