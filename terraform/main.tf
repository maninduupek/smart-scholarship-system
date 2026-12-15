# Existing Azure Resource Group
data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

# Existing Virtual Network
resource "azurerm_virtual_network" "main" {
  name                = "vnet-eastasia-1"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.main.name
  address_space       = ["172.16.0.0/16"]
}

# Existing Subnet
resource "azurerm_subnet" "main" {
  name                 = "snet-eastasia-1"
  resource_group_name  = data.azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["172.16.0.0/24"]
}

# Existing Network Security Group
resource "azurerm_network_security_group" "main" {
  name = "smart-scholarship-vm-nsg"

  location            = var.location
  resource_group_name = data.azurerm_resource_group.main.name
}

# Existing SSH Security Rule
resource "azurerm_network_security_rule" "ssh" {
  name                        = "SSH"
  priority                    = 300
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_address_prefix       = "192.248.50.253/32"
  destination_port_range      = "22"
  destination_address_prefix  = "*"
  resource_group_name         = data.azurerm_resource_group.main.name
  network_security_group_name = azurerm_network_security_group.main.name
}

# Allow HTTP traffic
resource "azurerm_network_security_rule" "http" {
  name                        = "Allow-HTTP-80"
  priority                    = 320
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = data.azurerm_resource_group.main.name
  network_security_group_name = azurerm_network_security_group.main.name
}

# Existing Frontend Security Rule
resource "azurerm_network_security_rule" "frontend" {
  name                        = "Allow-Frontend-3000"
  priority                    = 310
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3000"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = data.azurerm_resource_group.main.name
  network_security_group_name = azurerm_network_security_group.main.name
}

# Existing Azure Public IP
resource "azurerm_public_ip" "main" {
  name                = "smart-scholarship-vm-ip"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1"]
}

# Existing Azure Network Interface
resource "azurerm_network_interface" "main" {
  name                           = "smart-scholarship-vm683"
  location                       = var.location
  resource_group_name            = data.azurerm_resource_group.main.name
  accelerated_networking_enabled = true

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.main.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.main.id
  }
}

# Associate Network Interface with NSG
resource "azurerm_network_interface_security_group_association" "main" {
  network_interface_id      = azurerm_network_interface.main.id
  network_security_group_id = azurerm_network_security_group.main.id
}

# Existing Azure Linux Virtual Machine
resource "azurerm_linux_virtual_machine" "main" {
  name                = var.vm_name
  resource_group_name = data.azurerm_resource_group.main.name
  location            = var.location
  size                = "Standard_B2ls_v2"
  admin_username      = var.admin_username
  zone                = "1"
  secure_boot_enabled = true
  vtpm_enabled        = true

  network_interface_ids = [
    azurerm_network_interface.main.id
  ]

  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    name                 = "smart-scholarship-vm_OsDisk_1_2dc37b5063514e1794e429fe0bb26d2d"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 30
  }

  source_image_reference {
    publisher = "canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
  additional_capabilities {
    hibernation_enabled = false
    ultra_ssd_enabled   = false
  }

  boot_diagnostics {}
}
