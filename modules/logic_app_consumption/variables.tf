variable "name" {
  description = "Logic App (Consumption) name."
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

variable "enabled" {
  description = "Whether the workflow is enabled."
  type        = bool
  default     = true
}

variable "parameters" {
  description = "Workflow runtime parameters."
  type        = map(string)
  default     = {}
}

variable "workflow_parameters" {
  description = "Workflow parameter definitions as JSON strings."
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
