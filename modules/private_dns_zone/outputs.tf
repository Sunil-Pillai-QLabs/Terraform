output "id" {
  description = "Private DNS zone ID."
  value       = azurerm_private_dns_zone.this.id
}

output "name" {
  description = "Private DNS zone name."
  value       = azurerm_private_dns_zone.this.name
}
