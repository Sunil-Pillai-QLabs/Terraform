variable "name" { description = "Dashboard name."; type = string }
variable "resource_group_name" { description = "Resource group name."; type = string }
variable "location" { description = "Azure region."; type = string }
variable "dashboard_properties" { description = "Dashboard JSON properties."; type = string }
variable "default_tags" { description = "Default tags."; type = map(string) default = {} }
variable "tags" { description = "Additional tags."; type = map(string) default = {} }
