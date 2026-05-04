output "id" {
  description = "Logic App Standard ID."
  value       = azurerm_logic_app_standard.this.id
}

output "name" {
  description = "Logic App Standard name."
  value       = azurerm_logic_app_standard.this.name
}

output "default_hostname" {
  description = "Logic App Standard default hostname."
  value       = azurerm_logic_app_standard.this.default_hostname
}
