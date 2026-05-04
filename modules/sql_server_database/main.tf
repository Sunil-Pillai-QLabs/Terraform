terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
    random = {
      source = "hashicorp/random"
    }
  }
}

locals {
  merged_tags = merge(var.default_tags, var.tags)
  final_administrator_password = var.administrator_password != null ? var.administrator_password : random_password.admin_password[0].result
}

resource "random_password" "admin_password" {
  count   = var.administrator_password == null ? 1 : 0
  length  = 24
  special = true
}

resource "azurerm_mssql_server" "this" {
  name                          = var.server_name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  version                       = var.server_version
  administrator_login           = var.administrator_login
  administrator_login_password  = local.final_administrator_password
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = local.merged_tags
}

resource "azurerm_mssql_database" "this" {
  name      = var.database_name
  server_id = azurerm_mssql_server.this.id
  sku_name  = var.database_sku_name
  tags      = local.merged_tags
}
