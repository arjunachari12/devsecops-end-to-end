package aks.security

# Example: Ensure AKS clusters do not have public_secing_endpoint enabled (teaching example)
violation[reason] {
  input.resource_type == "azurerm_kubernetes_cluster"
  not input.properties.enable_private_cluster
  reason = "AKS cluster is not private. Consider enabling 'enable_private_cluster' for production clusters."
}
