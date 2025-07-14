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