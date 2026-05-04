variable "name" { description = "Smart detector alert name."; type = string }
variable "resource_group_name" { description = "Resource group name."; type = string }
variable "scope_resource_ids" { description = "Target resource IDs."; type = list(string) }
variable "detector_type" { description = "Detector type."; type = string default = "FailureAnomaliesDetector" }
variable "severity" { description = "Alert severity."; type = string default = "Sev3" }
variable "frequency" { description = "Evaluation frequency."; type = string default = "PT1M" }
variable "description" { description = "Alert description."; type = string default = null }
variable "enabled" { description = "Enable alert."; type = bool default = true }
variable "action_group_ids" { description = "Action group IDs."; type = list(string) default = [] }
variable "default_tags" { description = "Default tags."; type = map(string) default = {} }
variable "tags" { description = "Additional tags."; type = map(string) default = {} }
