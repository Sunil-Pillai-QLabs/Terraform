variable "name" { description = "Action Group name."; type = string }
variable "resource_group_name" { description = "Resource group name."; type = string }
variable "short_name" { description = "Action Group short name."; type = string }
variable "email_receivers" {
  description = "Email receivers."
  type = list(object({
    name          = string
    email_address = string
  }))
  default = []
}
variable "default_tags" { description = "Default tags."; type = map(string) default = {} }
variable "tags" { description = "Additional tags."; type = map(string) default = {} }
