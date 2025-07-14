resource "azurerm_container_group" "aci" {
  name                = "aci-datastreaming"
  location            = azurerm_resource_group.TFProyectoDataStreaming.location
  resource_group_name = azurerm_resource_group.TFProyectoDataStreaming.name
  os_type             = "Linux"

  container {
    name   = "api-futbol"
    image  = "${azurerm_container_registry.acr.login_server}/api-football:latest"
    cpu    = "0.5"
    memory = "1.5"

    ports {
      port     = 8080
      protocol = "TCP"
    }
  }

  ip_address_type = "Public"
  dns_name_label  = "aci-ds-${random_id.dns_suffix.hex}"

  image_registry_credential {
  server   = azurerm_container_registry.acr.login_server
  username = var.acr_username
  password = var.acr_password
  }
}

resource "random_id" "dns_suffix" {
  byte_length = 4
}
