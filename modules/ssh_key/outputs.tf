output "id" {
  description = "SSH key resource ID."
  value       = azurerm_ssh_public_key.this.id
}

output "name" {
  description = "SSH key resource name."
  value       = azurerm_ssh_public_key.this.name
}
