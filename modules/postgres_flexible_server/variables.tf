variable "name" {
  description = "PostgreSQL flexible server name."
  type        = string
}

variable "database_name" {
  description = "PostgreSQL database name."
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

variable "version" {
  description = "PostgreSQL version."
  type        = string
  default     = "14"
}

variable "delegated_subnet_id" {
  description = "Delegated subnet ID for private access."
  type        = string
  default     = null
}

variable "private_dns_zone_id" {
  description = "Private DNS zone ID for private access."
  type        = string
  default     = null
}

variable "administrator_login" {
  description = "Administrator username."
  type        = string
}

variable "administrator_password" {
  description = "Administrator password. If null, one is generated."
  type        = string
  default     = null
  sensitive   = true
}

variable "zone" {
  description = "Availability zone."
  type        = string
  default     = null
}

variable "storage_mb" {
  description = "Storage size in MB."
  type        = number
  default     = 32768
}

variable "sku_name" {
  description = "PostgreSQL flexible server SKU."
  type        = string
  default     = "B_Standard_B1ms"
}

variable "database_charset" {
  description = "Database charset."
  type        = string
  default     = "UTF8"
}

variable "database_collation" {
  description = "Database collation."
  type        = string
  default     = "en_US.utf8"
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
