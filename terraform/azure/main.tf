# Resource Group
resource "azurerm_resource_group" "rg" {
    name = var.resource_group_name
    location = var.location
}

# Virtual Network
resource "azurerm_virtual_network" "vnet" {
    name = var.vnet_name
    address_space = ["10.0.0.0/16"]
    location = azurerm_resource_group.rg.location
    resource_group_name = azurerm_resource_group.rg.name
}

# Subnet
resource "azurerm_subnet" "subnet" {
    name = var.subnet_name
    resource_group_name = azurerm_resource_group.rg.name
    virtual_network_name = azurerm_virtual_network.vnet.name
    address_prefixes = ["10.0.1.0/24"]
}

# Public IP
resource "azurerm_public_ip" "public_ip" {
    name = var.public_ip_name
    location = azurerm_resource_group.rg.location
    resource_group_name = azurerm_resource_group.rg.name
    allocation_method = "Static"
    sku = "Standard"
}

# Network Security Group
resource "azurerm_network_security_group" "nsg" {
    name = var.netsec_group_name
    location = azurerm_resource_group.rg.location
    resource_group_name = azurerm_resource_group.rg.name

    security_rule {
        name = "SSH"
        priority = 1001
        direction = "Inbound"
        access = "Allow"
        protocol = "Tcp"
        source_port_range = "*"
        destination_port_range = "22"
        source_address_prefix = "*"
        destination_address_prefix = "*"
    }

    security_rule {
        name = "HTTP"
        priority = 1002
        direction = "Inbound"
        access = "Allow"
        protocol = "Tcp"
        source_port_range = "*"
        destination_port_range = "80"
        source_address_prefix = "*"
        destination_address_prefix = "*"
    }
}

# Network Interface
resource "azurerm_network_interface" "nic" {
    name = var.netint_name
    location = azurerm_resource_group.rg.location
    resource_group_name = azurerm_resource_group.rg.name

    ip_configuration {
        name = "internal"
        subnet_id = azurerm_subnet.subnet.id
        private_ip_address_allocation = "Dynamic"
        public_ip_address_id = azurerm_public_ip.public_ip.id
    }
}

# NSG to NIC 
resource "azurerm_network_interface_security_group_association" "netintnsg" {
    network_interface_id = azurerm_network_interface.nic.id
    network_security_group_id = azurerm_network_security_group.nsg.id
}

# VM 
resource "azurerm_linux_virtual_machine" "vm" {
    name                = var.vm_name
    resource_group_name = azurerm_resource_group.rg.name
    location            = azurerm_resource_group.rg.location
    size                = "Standard_B1s" # Cheap/Free tier eligible
    admin_username      = var.admin_username
    
    network_interface_ids = [
        azurerm_network_interface.nic.id,
    ]

    admin_ssh_key {
        username = var.admin_username
        public_key = file("${path.module}/azure_ssh_key.pub")
    }

    os_disk {
        caching = "ReadWrite"
        storage_account_type = "Standard_LRS"
    }

    source_image_reference {
        publisher = "Debian"
        offer = "debian-11"
        sku = "11-gen2"
        version = "latest"
    }
}

resource "local_file" "azure_inventory" {
  content  = <<EOT
[azure_servers]
azure_vm ansible_host=${azurerm_linux_virtual_machine.vm.public_ip_address} ansible_user=${var.admin_username} ansible_ssh_private_key_file=./terraform/azure/azure_ssh_key
EOT
  filename = "${path.module}/../../inventories/azure.ini"
}