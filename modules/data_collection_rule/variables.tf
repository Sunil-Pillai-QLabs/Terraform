variable "name" { description = "Data Collection Rule name."; type = string }
variable "location" { description = "Azure region."; type = string }
variable "resource_group_name" { description = "Resource group name."; type = string }
variable "kind" { description = "DCR kind."; type = string default = "Linux" }
variable "log_analytics_workspace_id" { description = "Destination workspace ID."; type = string }
variable "streams" { description = "Data streams."; type = list(string) default = ["Microsoft-InsightsMetrics"] }
variable "default_tags" { description = "Default tags."; type = map(string) default = {} }
variable "tags" { description = "Additional tags."; type = map(string) default = {} }
