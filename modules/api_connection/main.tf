terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

locals {
  merged_tags = merge(var.default_tags, var.tags)
}

resource "azurerm_api_connection" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  managed_api_id      = var.managed_api_id
  display_name        = var.display_name
  parameter_values    = var.parameter_values
  tags                = local.merged_tags
}
