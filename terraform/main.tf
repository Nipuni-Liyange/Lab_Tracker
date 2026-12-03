terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "labtracker" {
  name     = "labtracker-rg"
  location = var.location
}

resource "azurerm_virtual_network" "labtracker" {
  name                = "labtracker-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = azurerm_resource_group.labtracker.name
}

resource "azurerm_subnet" "labtracker" {
  name                 = "labtracker-subnet"
  resource_group_name  = azurerm_resource_group.labtracker.name
  virtual_network_name = azurerm_virtual_network.labtracker.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "labtracker" {
  name                = "labtracker-public-ip"
  location            = var.location
  resource_group_name = azurerm_resource_group.labtracker.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_security_group" "labtracker" {
  name                = "labtracker-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.labtracker.name

  security_rule {
    name                       = "AllowHTTP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowSSH"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_source_cidr
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface" "labtracker" {
  name                = "labtracker-nic"
  location            = var.location
  resource_group_name = azurerm_resource_group.labtracker.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.labtracker.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.labtracker.id
  }
}

resource "azurerm_network_interface_security_group_association" "labtracker" {
  network_interface_id      = azurerm_network_interface.labtracker.id
  network_security_group_id = azurerm_network_security_group.labtracker.id
}

resource "azurerm_linux_virtual_machine" "labtracker" {
  name                = "labtracker-vm"
  resource_group_name = azurerm_resource_group.labtracker.name
  location            = var.location
  size                = var.vm_size
  admin_username      = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.labtracker.id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}
