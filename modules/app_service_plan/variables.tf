variable "name" {
  description = "App Service Plan name."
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

variable "os_type" {
  description = "OS type for App Service Plan (Linux or Windows)."
  type        = string
  default     = "Linux"
}

variable "sku_name" {
  description = "App Service Plan SKU."
  type        = string
  default     = "B1"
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
