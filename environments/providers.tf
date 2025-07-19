terraform {
  required_version = ">= 1.3.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.75.0"
    }
    databricks = {
      source  = "databricks/databricks"
      version = "1.82.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "tfstate-rg"
    storage_account_name = "tfstatedl"
    container_name       = "tfstate"
    key                  = "dev.tfstate"
  }
}
provider "random" {}

provider "azurerm" {
  features = {}

  client_id       = var.client_id
  client_secret   = var.client_secret
  tenant_id       = var.tenant_id
  subscription_id = var.subscription_id
}
provider "databricks" {
  host = azurerm_databricks_workspace.DBricks.workspace_url
}