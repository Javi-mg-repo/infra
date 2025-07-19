resource "azurerm_resource_group" "TFProyectoDataStreaming" {
  name     = "ProyectoDataStreaming"
  location = var.resource_group_location
}

resource "azurerm_databricks_workspace" "DBricks" {
  name                = "databricks-Datastreaming"
  resource_group_name = azurerm_resource_group.TFProyectoDataStreaming.name
  location            = azurerm_resource_group.TFProyectoDataStreaming.location
  sku                 = "trial"
  tags = {
    Environment = "development"
  }
}

data "azurerm_client_config" "current" {}

resource "databricks_cluster" "DBricks_cluster" {
  cluster_name            = "DataStreamingCluster"
  spark_version           = "11.3.x-photon-scala2.12"
  node_type_id            = "Standard_D4s_v3"
  autotermination_minutes = 30
  num_workers             = 0
  custom_tags = {
    Project = "DataStreaming"
    Owner   = "EquipoD-UAL"
  }
  spark_conf = {
    "spark.databricks.cluster.profile" = "singleNode"
    "spark.master"                     = "local[*]"
    "spark.ui.prometheus.enabled"      = "true"
    "spark.metrics.namespace"          = "spark-session"
  }
}

# Dependencias del clúster
resource "databricks_library" "example_library" {
  cluster_id = databricks_cluster.DBricks_cluster.id
  maven {
    coordinates = "com.microsoft.azure:azure-eventhubs-spark_2.12:2.3.21"
    repo        = "https://mvnrepository.com/artifact/com.microsoft.azure/azure-eventhubs-spark_2.12/2.3.21"
  }
}

# Permisos de acceso al cluster (poder attachear un cluster al notebook,...)
resource "databricks_permissions" "cluster_permissions" {
  cluster_id = databricks_cluster.DBricks_cluster.id
  access_control {
    group_name       = "users"
    permission_level = "CAN_ATTACH_TO"
  }
  access_control {
    group_name       = "users"
    permission_level = "CAN_RESTART"
  }
  access_control {
    group_name       = "users"
    permission_level = "CAN_MANAGE"
  }
}

# Azure Container Registry
resource "azurerm_container_registry" "acr" {
  name                = "acr${random_id.dns_suffix.hex}"
  resource_group_name = azurerm_resource_group.TFProyectoDataStreaming.name
  location            = azurerm_resource_group.TFProyectoDataStreaming.location
  sku                 = "Basic"
  admin_enabled       = true
}

# Event hub
resource "azurerm_eventhub_namespace" "evhubwp" {
  name                = "PDS-eventhubs"
  location            = azurerm_resource_group.TFProyectoDataStreaming.location
  resource_group_name = azurerm_resource_group.TFProyectoDataStreaming.name
  sku                 = "Basic" 
  capacity            = 1
}

resource "azurerm_eventhub" "eventhub" {
  name                = "PDS-eventhub"
  resource_group_name = azurerm_resource_group.TFProyectoDataStreaming.name
  namespace_name      = azurerm_eventhub_namespace.evhubwp.name
  partition_count     = 2
  message_retention   = 1
}

resource "azurerm_eventhub_namespace_authorization_rule" "eh_rule" {
  name                = "SharedAccessKey"
  namespace_name      = azurerm_eventhub_namespace.evhubwp.name
  resource_group_name = azurerm_resource_group.TFProyectoDataStreaming.name
  listen              = true
  send                = true
  manage              = true 
}

resource "azurerm_key_vault" "keyvault" {
  name                        = "kv-datastreaming-${random_id.dns_suffix.hex}" 
  location                    = azurerm_resource_group.TFProyectoDataStreaming.location
  resource_group_name         = azurerm_resource_group.TFProyectoDataStreaming.name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  purge_protection_enabled = false
  sku_name                    = "standard"
}

resource "azurerm_key_vault_access_policy" "this" {
  key_vault_id       = azurerm_key_vault.keyvault.id
  tenant_id          = data.azurerm_client_config.current.tenant_id
  object_id          = data.azurerm_client_config.current.object_id

  key_permissions    = ["Get", "List"]
  secret_permissions = ["Get", "Set", "List"]
}

# resource "databricks_secret_scope" "kv_scope" {
#   name = "kv-scope"

#   keyvault_metadata {
#     dns_name    = azurerm_key_vault.keyvault.vault_uri
#     resource_id = azurerm_key_vault.keyvault.id
#   }

#   depends_on = [azurerm_key_vault_access_policy.this]
# }

resource "azurerm_key_vault_secret" "secretoSAKN" {
  name         = "SharedAccessKeyname"
  value        = var.shared_access_key_name
  key_vault_id = azurerm_key_vault.keyvault.id

  depends_on = [azurerm_key_vault_access_policy.this]
}

resource "azurerm_key_vault_secret" "secretoEP" {
  name         = "EntityPath"
  value        = var.entity_path
  key_vault_id = azurerm_key_vault.keyvault.id

  depends_on = [azurerm_key_vault_access_policy.this]
}

resource "azurerm_key_vault_secret" "secretoNS" {
  name         = "NameSpace"
  value        = var.namespace
  key_vault_id = azurerm_key_vault.keyvault.id

  depends_on = [azurerm_key_vault_access_policy.this]
}

resource "azurerm_key_vault_secret" "eventhub_shared_key_secreto" {
  name         = "SharedAccessKey"
  value        = azurerm_eventhub_namespace_authorization_rule.eh_rule.primary_key
  key_vault_id = azurerm_key_vault.keyvault.id
  content_type = "text/plain"

  depends_on = [azurerm_key_vault_access_policy.this]
}

