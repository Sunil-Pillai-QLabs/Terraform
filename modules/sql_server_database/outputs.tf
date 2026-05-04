output "id" {
  description = "SQL database ID."
  value       = azurerm_mssql_database.this.id
}

output "name" {
  description = "SQL database name."
  value       = azurerm_mssql_database.this.name
}

output "server_id" {
  description = "SQL server ID."
  value       = azurerm_mssql_server.this.id
}

output "server_name" {
  description = "SQL server name."
  value       = azurerm_mssql_server.this.name
}

output "administrator_password" {
  description = "Final administrator password."
  value       = local.final_administrator_password
  sensitive   = true
}

output "connection_string" {
  description = "Basic SQL connection string."
  value       = "Server=tcp:${azurerm_mssql_server.this.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.this.name};User ID=${var.administrator_login};Password=${local.final_administrator_password};Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
  sensitive   = true
}
