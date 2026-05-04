terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

resource "azurerm_ssh_public_key" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  public_key          = var.public_key
  tags                = merge(var.default_tags, var.tags)
}
