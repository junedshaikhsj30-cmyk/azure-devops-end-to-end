resource "azurerm_resource_group" "devops_rg" {
  name     = "rg-azure-devops-dev"
  location = "Central India"

  tags = {
    Environment = "Development"
    Project     = "Azure-DevOps"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_virtual_network" "devops_vnet" {
  name                = "vnet-azure-devops-dev"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.devops_rg.location
  resource_group_name = azurerm_resource_group.devops_rg.name

  tags = {
    Environment = "Development"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_subnet" "aks_subnet" {
  name                 = "snet-aks"
  resource_group_name  = azurerm_resource_group.devops_rg.name
  virtual_network_name = azurerm_virtual_network.devops_vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_subnet" "app_subnet" {
  name                 = "snet-app"
  resource_group_name  = azurerm_resource_group.devops_rg.name
  virtual_network_name = azurerm_virtual_network.devops_vnet.name
  address_prefixes     = ["10.0.2.0/24"]
}

resource "azurerm_network_security_group" "aks_nsg" {
  name                = "nsg-aks-dev"
  location            = azurerm_resource_group.devops_rg.location
  resource_group_name = azurerm_resource_group.devops_rg.name

  tags = {
    Environment = "Development"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_network_security_group" "app_nsg" {
  name                = "nsg-app-dev"
  location            = azurerm_resource_group.devops_rg.location
  resource_group_name = azurerm_resource_group.devops_rg.name

  tags = {
    Environment = "Development"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_subnet_network_security_group_association" "aks_nsg_association" {
  subnet_id                 = azurerm_subnet.aks_subnet.id
  network_security_group_id = azurerm_network_security_group.aks_nsg.id
}

resource "azurerm_subnet_network_security_group_association" "app_nsg_association" {
  subnet_id                 = azurerm_subnet.app_subnet.id
  network_security_group_id = azurerm_network_security_group.app_nsg.id
}

resource "azurerm_container_registry" "devops_acr" {
  name                = "devopsacrjuned2026"
  resource_group_name = azurerm_resource_group.devops_rg.name
  location            = azurerm_resource_group.devops_rg.location
  sku                 = "Basic"
  admin_enabled       = false

  tags = {
    Environment = "Development"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_kubernetes_cluster" "devops_aks" {
  name                = "aks-azure-devops-dev"
  location            = azurerm_resource_group.devops_rg.location
  resource_group_name = azurerm_resource_group.devops_rg.name
  dns_prefix          = "aks-azure-devops-dev"

  default_node_pool {
    name           = "system"
    node_count     = 1
    vm_size        = "Standard_D2s_v5"
    vnet_subnet_id = azurerm_subnet.aks_subnet.id
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    load_balancer_sku = "standard"

    service_cidr   = "10.1.0.0/16"
    dns_service_ip = "10.1.0.10"
  }

  tags = {
    Environment = "Development"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = azurerm_container_registry.devops_acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.devops_aks.kubelet_identity[0].object_id
}