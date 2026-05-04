output "id" {
  description = "Logic App workflow ID."
  value       = azurerm_logic_app_workflow.this.id
}

output "name" {
  description = "Logic App workflow name."
  value       = azurerm_logic_app_workflow.this.name
}
