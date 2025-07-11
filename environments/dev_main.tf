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

provider "databricks" {
  host = azurerm_databricks_workspace.DBricks.workspace_url
}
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
  name                = "acrRepoDataSP"
  resource_group_name = azurerm_resource_group.TFProyectoDataStreaming.name
  location            = azurerm_resource_group.TFProyectoDataStreaming.location
  sku                 = "Basic"
  admin_enabled       = true
}

# Event hub
resource "azurerm_eventhub_namespace" "evhubwp" {
  name                = "testEventHubNamespace"
  location            = azurerm_resource_group.evhubwp.location
  resource_group_name = azurerm_resource_group.evhubwp.name
  sku                 = "Basic"   # Cambiar a Basic para menos costo
  capacity            = 1

  tags = {
    environment = "Development"
  }
}

resource "azurerm_eventhub" "eventhub" {
  name              = "testEventHub"
  namespace_id      = azurerm_eventhub_namespace.eventhub.id
  partition_count   = 1           # Solo 1 partición para ahorrar
  message_retention = 1           # mínimo 1 día
}
