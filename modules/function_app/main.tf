terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

locals {
  merged_tags = merge(var.default_tags, var.tags)
  app_insights_settings = merge(
    var.application_insights_instrumentation_key != null ? {
      APPINSIGHTS_INSTRUMENTATIONKEY = var.application_insights_instrumentation_key
    } : {},
    var.application_insights_connection_string != null ? {
      APPLICATIONINSIGHTS_CONNECTION_STRING = var.application_insights_connection_string
    } : {}
  )
  merged_app_settings = merge(local.app_insights_settings, var.app_settings)
}

resource "azurerm_linux_function_app" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = var.service_plan_id

  storage_account_name       = var.storage_account_name
  storage_account_access_key = var.storage_account_access_key

  https_only = var.https_only
  tags       = local.merged_tags

  site_config {}

  app_settings = local.merged_app_settings
}
