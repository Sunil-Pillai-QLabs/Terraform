variable "name" { description = "Runbook name."; type = string }
variable "location" { description = "Azure region."; type = string }
variable "resource_group_name" { description = "Resource group name."; type = string }
variable "automation_account_name" { description = "Automation account name."; type = string }
variable "runbook_type" { description = "Runbook type."; type = string default = "PowerShell" }
variable "log_verbose" { description = "Enable verbose logging."; type = bool default = false }
variable "log_progress" { description = "Enable progress logging."; type = bool default = false }
variable "description" { description = "Runbook description."; type = string default = null }
variable "content" { description = "Runbook script content."; type = string }
variable "default_tags" { description = "Default tags."; type = map(string) default = {} }
variable "tags" { description = "Additional tags."; type = map(string) default = {} }
