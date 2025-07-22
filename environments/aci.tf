resource "random_id" "dns_suffix" {
    byte_length = 2
}

resource "azurerm_storage_account" "grafanalmac" {
    name                     = "grafanavoldl${random_id.dns_suffix.hex}"  
    resource_group_name      = azurerm_resource_group.TFProyectoDataStreaming.name
    location                 = azurerm_resource_group.TFProyectoDataStreaming.location
    account_tier             = "Standard"            
    account_replication_type = "LRS"                   
}

resource "azurerm_storage_share" "fileshare" {
    name                 = "grafanadashboards"  
    storage_account_name = azurerm_storage_account.grafanalmac.name
    quota                = 50               
}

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
        port     = 8000
        protocol = "TCP"
    }
    environment_variables = {
        NameSpace           = var.namespace
        SharedAccessKeyName = var.shared_access_key_name
        SharedAccessKey     = var.shared_access_key
        EntityPath          = var.entity_path
    }
}

container {
    name   = "grafana-proyecto"
    image  = "grafana/grafana:main-ubuntu"
    cpu    = "0.5"
    memory = "1.5"

    ports {
        port     = 3000
        protocol = "TCP"
    }

    environment_variables = {
        GF_SECURITY_ALLOW_EMBEDDING = "true"
        GF_INSTALL_PLUGINS = "databricks-databricks-datasource"
    }

    volume {
        name       = "grafanafileshare"  
        mount_path = "/var/lib/grafana"
        read_only  = false
        share_name = azurerm_storage_share.fileshare.name

        storage_account_name = azurerm_storage_account.grafanalmac.name
        storage_account_key  = azurerm_storage_account.grafanalmac.primary_access_key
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


