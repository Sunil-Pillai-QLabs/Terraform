variable "name" { description = "Workspace name."; type = string }
variable "location" { description = "Azure region."; type = string }
variable "resource_group_name" { description = "Resource group name."; type = string }
variable "sku" { description = "Workspace SKU."; type = string default = "PerGB2018" }
variable "retention_in_days" { description = "Retention in days."; type = number default = 30 }
variable "default_tags" { description = "Default tags."; type = map(string) default = {} }
variable "tags" { description = "Additional tags."; type = map(string) default = {} }
