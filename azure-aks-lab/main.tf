terraform {
  required_version = "~> 1.16.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.2.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "stabestfstate001"
    container_name       = "tfstate001"
    key                  = "aks/terraform.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  # Configuration options
  features {}
}

resource "azurerm_resource_group" "rg" {
  name     = "lab-aks-rg"
  location = "westus"
}

resource "azurerm_kubernetes_cluster" "aks" {
  name                = "lab-aks1"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = "labaks1"

  node_provisioning_profile {
    mode = "Manual"
  }
  default_node_pool {
    name                 = "default"
    node_count           = 2
    vm_size              = "Standard_D2ads_v7"
    auto_scaling_enabled = false
    vnet_subnet_id       = azurerm_subnet.aks_subnet.id

    #min_count            = 2
    #max_count            = 2

    upgrade_settings {
      max_surge = "10%"
    }
  }

  network_profile {
    network_plugin    = "azure"
    load_balancer_sku = "standard"
    network_policy    = "azure"
    service_cidr      = "10.30.0.0/16"
    dns_service_ip    = "10.30.0.10"
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.aks.id]
  }

  depends_on = [azurerm_role_assignment.aks_network]

  sku_tier = "Free"

  tags = {
    Environment = "Dev"
  }
}

resource "azurerm_virtual_network" "aks_vnet" {
  name                = "lab-aks-vnet"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.20.0.0/16"]
}

resource "azurerm_subnet" "aks_subnet" {
  name                 = "aks-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.aks_vnet.name
  address_prefixes     = ["10.20.1.0/24"]
}

#Use a user-assigned managed identity, create it before AKS, and assign its networking permissions through Terraform
resource "azurerm_user_assigned_identity" "aks" {
  name                = "lab-aks-identity"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}

resource "azurerm_role_assignment" "aks_network" {
  scope                = azurerm_subnet.aks_subnet.id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.aks.principal_id
}