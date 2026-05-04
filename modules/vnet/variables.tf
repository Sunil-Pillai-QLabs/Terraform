variable "name" {
  description = "Virtual network name."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9._-]{2,64}$", var.name))
    error_message = "VNet name must be 2-64 chars and use letters, numbers, dot, underscore, or hyphen."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "address_space" {
  description = "Address space for the VNet."
  type        = list(string)
}

variable "dns_servers" {
  description = "Optional custom DNS servers."
  type        = list(string)
  default     = null
}

variable "subnets" {
  description = "Subnets to create in this VNet."
  type = list(object({
    name              = string
    address_prefixes  = list(string)
    service_endpoints = optional(list(string))
  }))
  default = []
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
