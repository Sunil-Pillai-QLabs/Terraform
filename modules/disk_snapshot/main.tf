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

resource "azurerm_managed_disk" "this" {
  name                 = var.disk_name
  location             = var.location
  resource_group_name  = var.resource_group_name
  storage_account_type = var.storage_account_type
  create_option        = var.create_option
  disk_size_gb         = var.disk_size_gb
  tags                 = local.merged_tags
}

resource "azurerm_snapshot" "this" {
  count               = var.create_snapshot ? 1 : 0
  name                = coalesce(var.snapshot_name, "${var.disk_name}-snapshot")
  location            = var.location
  resource_group_name = var.resource_group_name
  create_option       = "Copy"
  source_resource_id  = azurerm_managed_disk.this.id
  tags                = local.merged_tags
}
