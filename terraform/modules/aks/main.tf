# AKS module (teaching-friendly, opinionated defaults)
variable "resource_group_name" {}
variable "location" {}
variable "aks_name" {}
variable "node_count" { default = 1 }
variable "enable_private_cluster" { type = bool, default = false }
variable "api_server_authorized_ip_ranges" { type = list(string), default = [] }

# AKS Cluster with SystemAssigned identity and RBAC enabled
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.aks_name

  default_node_pool {
    name       = "default"
    node_count = var.node_count
    vm_size    = "Standard_DS2_v2"
    # For teaching: keep minimal, but one should add node taints/labels in production
  }

  identity {
    type = "SystemAssigned"
  }

  role_based_access_control {
    enabled = true
  }

  # Optional: make API server private and/or restrict authorized IP ranges
  enable_private_cluster = var.enable_private_cluster
  api_server_authorized_ip_ranges = var.api_server_authorized_ip_ranges

  addon_profile {
    kube_dashboard {
      enabled = false
    }
    oms_agent {
      enabled = false
    }
  }

  # Basic networking is left to defaults for the lab; in production, configure VNET integration and network policies.
}

# Assign AcrPull role to the AKS system-assigned identity for the provided ACR (if created in root module)
# This resource will be created by the root module using azurerm_role_assignment referencing the AKS cluster principal.

output "aks_name" {
  value = azurerm_kubernetes_cluster.aks.name
}

output "kube_config" {
  value     = azurerm_kubernetes_cluster.aks.kube_config[0]
  sensitive = true
}
