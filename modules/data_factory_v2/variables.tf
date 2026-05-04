variable "name" {
  description = "Data Factory name."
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

variable "managed_virtual_network_enabled" {
  description = "Enable managed virtual network."
  type        = bool
  default     = false
}

variable "public_network_enabled" {
  description = "Enable public network access."
  type        = bool
  default     = true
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
