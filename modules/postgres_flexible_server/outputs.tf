output "id" {
  description = "PostgreSQL flexible server ID."
  value       = azurerm_postgresql_flexible_server.this.id
}

output "name" {
  description = "PostgreSQL flexible server name."
  value       = azurerm_postgresql_flexible_server.this.name
}

output "database_id" {
  description = "PostgreSQL database ID."
  value       = azurerm_postgresql_flexible_server_database.this.id
}

output "database_name" {
  description = "PostgreSQL database name."
  value       = azurerm_postgresql_flexible_server_database.this.name
}

output "administrator_password" {
  description = "Final administrator password."
  value       = local.final_administrator_password
  sensitive   = true
}

output "fqdn" {
  description = "PostgreSQL server FQDN."
  value       = azurerm_postgresql_flexible_server.this.fqdn
}
