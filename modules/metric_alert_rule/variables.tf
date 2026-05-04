variable "name" { description = "Metric alert name."; type = string }
variable "resource_group_name" { description = "Resource group name."; type = string }
variable "scopes" { description = "Target resource IDs."; type = list(string) }
variable "description" { description = "Alert description."; type = string default = null }
variable "severity" { description = "Alert severity."; type = number default = 3 }
variable "enabled" { description = "Enable alert."; type = bool default = true }
variable "frequency" { description = "Evaluation frequency."; type = string default = "PT1M" }
variable "window_size" { description = "Evaluation window."; type = string default = "PT5M" }
variable "metric_namespace" { description = "Metric namespace."; type = string }
variable "metric_name" { description = "Metric name."; type = string }
variable "aggregation" { description = "Aggregation type."; type = string default = "Average" }
variable "operator" { description = "Comparison operator."; type = string default = "GreaterThan" }
variable "threshold" { description = "Alert threshold."; type = number }
variable "action_group_ids" { description = "Action group IDs."; type = list(string) default = [] }
variable "default_tags" { description = "Default tags."; type = map(string) default = {} }
variable "tags" { description = "Additional tags."; type = map(string) default = {} }
