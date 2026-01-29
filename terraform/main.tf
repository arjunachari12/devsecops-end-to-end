terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>3.0"  # pin provider for reproducibility
    }
  }
}

provider "azurerm" {
  features {}
}

# Module: AKS (teaching-friendly minimal module)
module "aks" {
  source              = "./modules/aks"
  resource_group_name = var.resource_group_name
  location            = var.location
  aks_name            = var.aks_name
  node_count          = var.node_count
  # Expose enable_private_cluster for lab variations
  enable_private_cluster = var.enable_private_cluster
}

# Optional: create Azure Container Registry for full E2E flow
resource "azurerm_container_registry" "acr" {
  count               = var.create_acr ? 1 : 0
  name                = var.acr_name != "" ? var.acr_name : "acr${random_integer.acr_suffix.result}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Standard"
  admin_enabled       = false
}

resource "random_integer" "acr_suffix" {
  count = var.create_acr ? 1 : 0
  min   = 10000
  max   = 99999
}


# Workaround output for principal_id — read the cluster after it's created (teaching note)
data "azurerm_kubernetes_cluster" "aks_cluster" {
  name                = module.aks.aks_name
  resource_group_name = var.resource_group_name
  depends_on = [module.aks]
}

# Use a local value to expose principal id
locals {
  aks_principal_id = try(data.azurerm_kubernetes_cluster.aks_cluster.identity[0].principal_id, "")
}

# Replace role assignment principal reference to local
resource "azurerm_role_assignment" "aks_acr_pull_fixed" {
  count                = var.create_acr ? 1 : 0
  scope                = azurerm_container_registry.acr[0].id
  role_definition_name = "AcrPull"
  principal_id         = local.aks_principal_id
  depends_on = [data.azurerm_kubernetes_cluster.aks_cluster]
}

# Resource group (moved here so ACR can reference it)
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

output "aks_name" {
  value = module.aks.aks_name
}

output "acr_name" {
  value = var.create_acr ? azurerm_container_registry.acr[0].name : ""
  sensitive = false
}

output "acr_login_server" {
  value = var.create_acr ? azurerm_container_registry.acr[0].login_server : ""
  sensitive = false
}

output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}
