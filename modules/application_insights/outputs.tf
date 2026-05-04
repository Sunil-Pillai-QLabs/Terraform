output "id" { description = "Application Insights ID."; value = azurerm_application_insights.this.id }
output "name" { description = "Application Insights name."; value = azurerm_application_insights.this.name }
output "instrumentation_key" {
  description = "Instrumentation key."
  value       = azurerm_application_insights.this.instrumentation_key
  sensitive   = true
}
