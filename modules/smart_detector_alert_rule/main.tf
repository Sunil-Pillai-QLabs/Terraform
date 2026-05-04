terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

resource "azurerm_monitor_smart_detector_alert_rule" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  scope_resource_ids  = var.scope_resource_ids
  detector_type       = var.detector_type
  severity            = var.severity
  frequency           = var.frequency
  description         = var.description
  enabled             = var.enabled
  tags                = merge(var.default_tags, var.tags)

  dynamic "action_group" {
    for_each = var.action_group_ids
    content {
      ids = [action_group.value]
    }
  }
}
