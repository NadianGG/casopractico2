# -----------------------------
# AKS (Azure Kubernetes Service)
# Clúster de Kubernetes gestionado donde se despliega Jenkins
# -----------------------------

# Crea el clúster AKS con un único nodo para minimizar costes
# dns_prefix se usa para construir el FQDN del API server
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = var.aks_name

  # Pool de nodos con 1 VM de tamaño económico (suficiente para Jenkins en dev)
  default_node_pool {
    name       = "default"
    node_count = 1
    vm_size    = "Standard_B2as_v2"
  }

  # Identidad administrada por Azure; necesaria para asignar el rol AcrPull al ACR
  identity {
    type = "SystemAssigned"
  }
}
