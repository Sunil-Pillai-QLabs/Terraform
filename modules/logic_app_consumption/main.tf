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

resource "azurerm_logic_app_workflow" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  enabled             = var.enabled
  tags                = local.merged_tags

  parameters = var.parameters

  workflow_parameters = var.workflow_parameters
}
