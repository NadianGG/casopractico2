# -----------------------------
# Outputs ACR
# Expone los datos de conexión al registro de imágenes
# -----------------------------

# Nombre final del ACR (incluye el sufijo aleatorio generado)
output "acr_name" {
  value = azurerm_container_registry.acr.name
}

# URL del servidor de login; se usa en docker/podman login y en los playbooks de Ansible
output "acr_login_server" {
  value = azurerm_container_registry.acr.login_server
}

# Usuario administrador del ACR para autenticación con usuario/contraseña
output "acr_admin_username" {
  value = azurerm_container_registry.acr.admin_username
}

# Contraseña del admin; marcada sensitive para que no aparezca en logs de terraform apply
output "acr_admin_password" {
  value     = azurerm_container_registry.acr.admin_password
  sensitive = true
}

# -----------------------------
# Outputs VM
# Expone los datos de acceso a la máquina virtual
# -----------------------------

# IP pública de la VM; necesaria para el inventario de Ansible
output "public_ip" {
  value = azurerm_public_ip.public_ip.ip_address
}

# Comando SSH listo para usar con la clave generada por Terraform
output "ssh_command" {
  value = "ssh -i vm-nadian-key.pem azureuser@${azurerm_public_ip.public_ip.ip_address}"
}

# -----------------------------
# Outputs AKS
# Expone los datos de conexión al clúster de Kubernetes
# -----------------------------

# Nombre del clúster AKS desplegado
output "aks_name" {
  value = azurerm_kubernetes_cluster.aks.name
}

# Kubeconfig completo para conectarse al clúster; sensitive porque contiene credenciales
output "aks_kube_config" {
  value     = azurerm_kubernetes_cluster.aks.kube_config_raw
  sensitive = true
}
