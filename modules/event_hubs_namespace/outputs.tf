output "id" {
  description = "Event Hubs namespace ID."
  value       = azurerm_eventhub_namespace.this.id
}

output "name" {
  description = "Event Hubs namespace name."
  value       = azurerm_eventhub_namespace.this.name
}
