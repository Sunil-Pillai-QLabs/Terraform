variable "name" { description = "Application Insights name."; type = string }
variable "location" { description = "Azure region."; type = string }
variable "resource_group_name" { description = "Resource group name."; type = string }
variable "workspace_id" { description = "Log Analytics Workspace ID."; type = string default = null }
variable "application_type" { description = "Application type."; type = string default = "web" }
variable "default_tags" { description = "Default tags."; type = map(string) default = {} }
variable "tags" { description = "Additional tags."; type = map(string) default = {} }
