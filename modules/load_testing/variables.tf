variable "name" { description = "Load Testing resource name."; type = string }
variable "location" { description = "Azure region."; type = string }
variable "resource_group_name" { description = "Resource group name."; type = string }
variable "description" { description = "Load test description."; type = string default = null }
variable "default_tags" { description = "Default tags."; type = map(string) default = {} }
variable "tags" { description = "Additional tags."; type = map(string) default = {} }
