variable "resource_group_name" {
  default = "azure-rg"
}

variable "location" {
  default = "Central US"
}

variable "admin_username" {
  default = "june_admin"
}

variable "vnet_name" {
    default = "azurerm_MC_vnet"
}

variable "subnet_name" {
    default = "azurerm_MC_subnet"
}

variable "public_ip_name" {
    default = "azurerm_MC_ip"
}

variable "netsec_group_name" {
    default = "azurerm_MC_nsg"
}

variable "netint_name" {
    default = "azurerm_MC_nic"
}

variable "vm_name" {
    default = "azurerm-MC-vm"
}