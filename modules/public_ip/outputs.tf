output "id" {
  description = "Public IP resource ID."
  value       = azurerm_public_ip.this.id
}

output "name" {
  description = "Public IP name."
  value       = azurerm_public_ip.this.name
}

output "ip_address" {
  description = "Assigned public IP address."
  value       = azurerm_public_ip.this.ip_address
}
