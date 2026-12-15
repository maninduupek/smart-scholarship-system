variable "resource_group_name" {
  description = "Existing Azure resource group"
  type        = string
  default     = "rg-smart-scholarship"
}

variable "location" {
  description = "Azure resource location"
  type        = string
  default     = "eastasia"
}

variable "vm_name" {
  description = "Existing Azure virtual machine name"
  type        = string
  default     = "smart-scholarship-vm"
}

variable "admin_username" {
  description = "Azure VM administrator username"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "Existing Azure VM SSH public key"
  type        = string
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
  sensitive   = true
}
