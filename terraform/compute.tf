resource "azurerm_managed_disk" "postgres_data" {
  name                 = "612-animalitos-pgdata-${var.ENVIRONMENT}"
  location             = var.LOCATION
  resource_group_name  = azurerm_resource_group.animalitos_rg.name
  storage_account_type = "Standard_LRS"
  create_option        = "Empty"
  disk_size_gb         = 10
}

resource "azurerm_linux_virtual_machine" "animalitos_vm" {
  name                = "612-vm-animalitos-api-${var.ENVIRONMENT}"
  resource_group_name = azurerm_resource_group.animalitos_rg.name
  location            = var.LOCATION
  size                = var.VM_SIZE
  admin_username      = "adminuser"
  custom_data = filebase64("./scripts/docker-install.tpl")
  network_interface_ids = [
    azurerm_network_interface.animalitos_nic.id,
  ]

  admin_ssh_key {
    username   = "adminuser"
    public_key = file("./keys/animalitos_key.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}

resource "azurerm_virtual_machine_data_disk_attachment" "postgres_disk" {
  managed_disk_id    = azurerm_managed_disk.postgres_data.id
  virtual_machine_id = azurerm_linux_virtual_machine.animalitos_vm.id
  lun                = 0
  caching            = "ReadWrite"
}
