variable "resource_group_location" {
  type        = string
  default     = "West Europe"
  description = "Location of the resource group."
}
variable "acr_username" {
  type = string
}

variable "acr_password" {
  type = string
  sensitive = true
}
variable "namespace" {
  type = string
}

variable "shared_access_key_name" {
  type = string
}

variable "shared_access_key" {
  type = string
  sensitive = true
}

variable "entity_path" {
  type = string
}
