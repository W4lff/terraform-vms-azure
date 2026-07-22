output "vm_names" {
  value = azurerm_linux_virtual_machine.this[*].name
}

output "public_ip_addresses" {
  value = azurerm_public_ip.this[*].ip_address
}

output "private_ip_addresses" {
  value = azurerm_network_interface.this[*].private_ip_address
}

output "nic_ids" {
  value = azurerm_network_interface.this[*].id
}
