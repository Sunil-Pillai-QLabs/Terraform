variable "name" {
  description = "Function App name."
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

variable "storage_account_name" {
  description = "Backing storage account name."
  type        = string
}

variable "storage_account_access_key" {
  description = "Storage account access key."
  type        = string
  sensitive   = true
}

variable "https_only" {
  description = "Enforce HTTPS only."
  type        = bool
  default     = true
}

variable "app_settings" {
  description = "Function app settings."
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
