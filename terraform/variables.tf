variable "subscription_id" {
  type = string
}

variable "location" {
  default = "centralindia"
}

variable "vm_size" {
  default = "Standard_B2s"
}

variable "ssh_public_key" {
  type = string
}

variable "ssh_source_cidr" {
  type = string
}
