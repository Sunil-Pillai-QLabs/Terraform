variable "name" {
  description = "Virtual machine name."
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

variable "size" {
  description = "VM size SKU."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Administrator username."
  type        = string
}

variable "disable_password_authentication" {
  description = "Disable password login and use SSH key."
  type        = bool
  default     = true
}

variable "admin_password" {
  description = "Administrator password when password auth is enabled."
  type        = string
  default     = null
  sensitive   = true
}

variable "admin_ssh_public_key" {
  description = "SSH public key when SSH auth is used."
  type        = string
  default     = null
}

variable "network_interface_ids" {
  description = "Network interface IDs to attach."
  type        = list(string)
}

variable "computer_name" {
  description = "Guest OS computer name."
  type        = string
  default     = null
}

variable "os_disk_caching" {
  description = "OS disk caching mode."
  type        = string
  default     = "ReadWrite"
}

variable "os_disk_storage_account_type" {
  description = "OS disk storage account type."
  type        = string
  default     = "Standard_LRS"
}

variable "image_publisher" {
  description = "Image publisher."
  type        = string
  default     = "Canonical"
}

variable "image_offer" {
  description = "Image offer."
  type        = string
  default     = "0001-com-ubuntu-server-jammy"
}

variable "image_sku" {
  description = "Image SKU."
  type        = string
  default     = "22_04-lts-gen2"
}

variable "image_version" {
  description = "Image version."
  type        = string
  default     = "latest"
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
