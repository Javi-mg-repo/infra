terraform {
  required_version = ">= 0.14"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.1.0"
    }
    databricks = {
      source  = "databricks/databricks"
      version = "1.82.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "tfstate-rg"
    storage_account_name = "datatfstatedl"
    container_name       = "tfstate"
    key                  = "dev.tfstate"
  }
}
provider "azurerm" {
  features {}
}
resource "azurerm_resource_group" "TFProyectoDataStreaming" {
  name     = "ProyectoDataStreaming"
  location = "West Europe"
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

resource "azurerm_container_registry" "acr" {
  name                = "acrRepo"
  resource_group_name = azurerm_resource_group.TFProyectoDataStreaming.name
  location            = azurerm_resource_group.TFProyectoDataStreaming.location
  sku                 = "Basic"
  admin_enabled       = true
}

