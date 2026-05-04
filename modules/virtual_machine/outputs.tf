output "id" {
  description = "Virtual machine ID."
  value       = azurerm_linux_virtual_machine.this.id
}

output "name" {
  description = "Virtual machine name."
  value       = azurerm_linux_virtual_machine.this.name
}

output "private_ip_address" {
  description = "Primary private IP address."
  value       = azurerm_linux_virtual_machine.this.private_ip_address
}
