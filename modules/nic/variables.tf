variable "name" {
  description = "NIC name."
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

variable "ip_configuration_name" {
  description = "IP configuration name."
  type        = string
  default     = "ipconfig1"
}

variable "subnet_id" {
  description = "Subnet ID for the NIC."
  type        = string
}

variable "private_ip_address_allocation" {
  description = "Private IP allocation mode (Dynamic or Static)."
  type        = string
  default     = "Dynamic"
}

variable "private_ip_address" {
  description = "Static private IP when allocation is Static."
  type        = string
  default     = null
}

variable "public_ip_address_id" {
  description = "Optional public IP ID."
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
