output "id" {
  description = "Container App ID."
  value       = azurerm_container_app.this.id
}

output "name" {
  description = "Container App name."
  value       = azurerm_container_app.this.name
}

output "latest_revision_fqdn" {
  description = "Latest revision public FQDN."
  value       = azurerm_container_app.this.latest_revision_fqdn
}
