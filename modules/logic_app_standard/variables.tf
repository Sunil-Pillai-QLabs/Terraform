variable "name" {
  description = "Logic App Standard name."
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

variable "app_service_plan_id" {
  description = "App Service Plan ID."
  type        = string
}

variable "storage_account_name" {
  description = "Storage account name used by Logic App Standard."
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
  description = "App settings map."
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
