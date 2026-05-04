variable "disk_name" {
  description = "Managed disk name."
  type        = string
}

variable "snapshot_name" {
  description = "Snapshot name."
  type        = string
  default     = null
}

variable "create_snapshot" {
  description = "Whether to create a snapshot from the disk."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "storage_account_type" {
  description = "Disk storage account type."
  type        = string
  default     = "Standard_LRS"
}

variable "create_option" {
  description = "Disk create option."
  type        = string
  default     = "Empty"
}

variable "disk_size_gb" {
  description = "Disk size in GB."
  type        = number
  default     = 128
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
