terraform {
  required_version = "1.16.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "stabestfstate001"
    container_name       = "tfstate001"
    key                  = "storage/terraform.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  # Configuration options
  features {}
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-storage-lab"
  location = "westus"
}

module "storage_account" {
  source                   = "../../modules/storage-account"
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_replication_type = "LRS"
  access_tier              = "Hot"

  tags = {
    environment = "Dev"
    Project     = "Terraform Lab"
    ManagedBy   = "Terraform"
  }
}

