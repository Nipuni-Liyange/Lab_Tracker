variable "subscription_id" {
  type = string
}

variable "location" {
  default = "centralindia"
}

variable "vm_size" {
  default = "Standard_B2ls_v2"
}

variable "ssh_public_key" {
  type = string
}

variable "ssh_source_cidr" {
  type = string
}
