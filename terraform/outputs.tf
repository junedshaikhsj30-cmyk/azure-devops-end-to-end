output "resource_group_name" {
  value = azurerm_resource_group.devops_rg.name
}

output "resource_group_location" {
  value = azurerm_resource_group.devops_rg.location
}

output "vnet_name" {
  value = azurerm_virtual_network.devops_vnet.name
}

output "aks_subnet_id" {
  value = azurerm_subnet.aks_subnet.id
}

output "app_subnet_id" {
  value = azurerm_subnet.app_subnet.id
}

output "acr_login_server" {
  value = azurerm_container_registry.devops_acr.login_server
}

output "acr_name" {
  value = azurerm_container_registry.devops_acr.name
}

output "aks_cluster_name" {
  value = azurerm_kubernetes_cluster.devops_aks.name
}

output "aks_kube_config_command" {
  value = "az aks get-credentials --resource-group ${azurerm_resource_group.devops_rg.name} --name ${azurerm_kubernetes_cluster.devops_aks.name}"
}