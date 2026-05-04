variable "name" {
  description = "Public IP name."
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

variable "allocation_method" {
  description = "Allocation method (Static or Dynamic)."
  type        = string
  default     = "Static"
}

variable "sku" {
  description = "Public IP SKU."
  type        = string
  default     = "Standard"
}

variable "domain_name_label" {
  description = "Optional DNS label."
  type        = string
  default     = null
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
