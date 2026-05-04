variable "name" {
  description = "Network Security Group name."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9._-]{1,80}$", var.name))
    error_message = "NSG name must be 1-80 chars and use letters, numbers, dot, underscore, or hyphen."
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

variable "security_rules" {
  description = "Optional NSG rules."
  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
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
