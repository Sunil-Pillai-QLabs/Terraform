output "id" {
  description = "Function App ID."
  value       = azurerm_linux_function_app.this.id
}

output "name" {
  description = "Function App name."
  value       = azurerm_linux_function_app.this.name
}

output "default_hostname" {
  description = "Function App default hostname."
  value       = azurerm_linux_function_app.this.default_hostname
}
