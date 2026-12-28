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
    key                  = "appgw/terraform.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  # Configuration options
  features {}
}

resource "azurerm_resource_group" "agic" {
  name     = "agic-rg"
  location = "westus"
}

resource "azurerm_virtual_network" "agic" {
  name                = "agic-vnet"
  location            = azurerm_resource_group.agic.location
  resource_group_name = azurerm_resource_group.agic.name
  address_space       = ["192.168.0.0/24"]
}

resource "azurerm_subnet" "agic" {
  name                 = "agic-subnet"
  resource_group_name  = azurerm_resource_group.agic.name
  virtual_network_name = azurerm_virtual_network.agic.name
  address_prefixes     = ["192.168.0.0/24"]
}

resource "azurerm_public_ip" "agic" {
  name                = "agic-pip"
  location            = azurerm_resource_group.agic.location
  resource_group_name = azurerm_resource_group.agic.name
  allocation_method   = "Static"
  sku                 = "Standard"

  domain_name_label = "abe-aks-agic-lab"
}

locals {
  backend_address_pool_name      = "default-backend-pool"
  frontend_port_name             = "http-port"
  frontend_ip_configuration_name = "public-frontend"
  http_setting_name              = "default-http-settings"
  listener_name                  = "default-listener"
  request_routing_rule_name      = "default-rule"
}

resource "azurerm_application_gateway" "agic" {
  name                = "agic-appgw"
  location            = azurerm_resource_group.agic.location
  resource_group_name = azurerm_resource_group.agic.name

  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"
    capacity = 2
  }

  gateway_ip_configuration {
    name      = "gateway-ip-configuration"
    subnet_id = azurerm_subnet.agic.id
  }

  frontend_port {
    name = local.frontend_port_name
    port = 80
  }

  frontend_ip_configuration {
    name                 = local.frontend_ip_configuration_name
    public_ip_address_id = azurerm_public_ip.agic.id
  }

  backend_address_pool {
    name = local.backend_address_pool_name
  }

  backend_http_settings {
    name                  = local.http_setting_name
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  http_listener {
    name                           = local.listener_name
    frontend_ip_configuration_name = local.frontend_ip_configuration_name
    frontend_port_name             = local.frontend_port_name
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = local.request_routing_rule_name
    rule_type                  = "Basic"
    http_listener_name         = local.listener_name
    backend_address_pool_name  = local.backend_address_pool_name
    backend_http_settings_name = local.http_setting_name
    priority                   = 100
  }
}

data "azurerm_virtual_network" "aks" {
  name                = "lab-aks-vnet"
  resource_group_name = "lab-aks-rg"
}

resource "azurerm_virtual_network_peering" "agic_to_aks" {
  name                      = "agic-to-aks"
  resource_group_name       = azurerm_resource_group.agic.name
  virtual_network_name      = azurerm_virtual_network.agic.name
  remote_virtual_network_id = data.azurerm_virtual_network.aks.id

  allow_virtual_network_access = true
}

resource "azurerm_virtual_network_peering" "aks_to_agic" {
  name                      = "aks-to-agic"
  resource_group_name       = "lab-aks-rg"
  virtual_network_name      = data.azurerm_virtual_network.aks.name
  remote_virtual_network_id = azurerm_virtual_network.agic.id

  allow_virtual_network_access = true
}