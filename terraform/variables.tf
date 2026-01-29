variable "resource_group_name" {
  type        = string
  description = "Name of the resource group for AKS"
}

variable "location" {
  type        = string
  default     = "eastus"
}

variable "aks_name" {
  type        = string
  description = "AKS cluster name"
}

variable "node_count" {
  type    = number
  default = 1
}

variable "enable_private_cluster" {
  type    = bool
  default = false
  description = "Optional: enable private AKS API server for lab/production hardened deployments"
}

# Optional ACR configuration: if create_acr=true, Terraform will create a Container Registry
variable "create_acr" {
  type    = bool
  default = false
}

variable "acr_name" {
  type    = string
  default = ""
  description = "Optional: name of the Azure Container Registry to create. If empty and create_acr=true, a name will be auto-generated."
}
