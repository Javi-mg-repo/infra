terraform {
  required_version = ">= 0.14"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.1.0"
    }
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
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  sku                 = "trial"

  tags = {
    Environment = "development"
  }
}

resource "azurerm_databricks_cluster" "DBricks_cluster" {
  workspace_id = azurerm_databricks_workspace.DBricks.id
  
  cluster_name = "DataStreamingCluster"

  runtime_engine = "PHOTON"

  spark_version = "11.3.x-scala2.12" 

  node_type_id = "Standard_D4s_v3" 
  
  num_workers = 0 

  autotermination_minutes = 30

  custom_tags = {
    Project = "DataStreaming"
    Owner   = "EquipoD-UAL"
  }

  spark_conf = {
    "spark.ui.prometheus.enabled" = "true"
    "spark.metrics.namespace" = "spark-session"
  }
}
