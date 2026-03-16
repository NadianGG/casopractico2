# -----------------------------
# ACR (Azure Container Registry)
# Registro privado de imágenes Docker usado por AKS y Ansible
# -----------------------------

# El nombre del ACR debe ser único globalmente en Azure, por eso se añade un sufijo aleatorio de 6 caracteres
resource "random_string" "acr_suffix" {
  length  = 6
  upper   = false
  special = false
}

# Crea el registro de contenedores con SKU Basic (suficiente para uso dev/test)
# admin_enabled = true permite autenticarse con usuario/contraseña (necesario para Ansible/Podman)
resource "azurerm_container_registry" "acr" {
  name                = "${var.acr_name_prefix}${random_string.acr_suffix.result}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  sku           = "Basic"
  admin_enabled = true
}

# Asigna el rol AcrPull a la identidad del nodo de AKS
# Permite que los nodos de Kubernetes descarguen imágenes del ACR sin credenciales explícitas
resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}
