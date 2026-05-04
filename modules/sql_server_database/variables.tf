variable "server_name" {
  description = "Azure SQL server name."
  type        = string
}

variable "database_name" {
  description = "Azure SQL database name."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "server_version" {
  description = "SQL server version."
  type        = string
  default     = "12.0"
}

variable "administrator_login" {
  description = "SQL administrator login."
  type        = string
}

variable "administrator_password" {
  description = "SQL administrator password. If null, one is generated."
  type        = string
  default     = null
  sensitive   = true
}

variable "public_network_access_enabled" {
  description = "Allow public network access to SQL server."
  type        = bool
  default     = true
}

variable "database_sku_name" {
  description = "SQL database SKU name."
  type        = string
  default     = "S0"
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
