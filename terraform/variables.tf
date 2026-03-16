# Región de Azure donde se despliegan todos los recursos
variable "location" {
  default = "francecentral"
}

# Nombre del Resource Group contenedor del proyecto
variable "rg_name" {
  default = "rg-nadian"
}

# Red virtual principal que aloja la subnet de la VM
variable "vnet_name" {
  default = "vnet-nadian"
}

# Subnet dentro de la VNet donde se conecta la NIC de la VM
variable "subnet_name" {
  default = "subnet-nadian"
}

# Network Security Group que controla el tráfico entrante/saliente
variable "nsg_name" {
  default = "nsg-nadian"
}

# IP pública estática asignada a la VM para acceso externo
variable "public_ip_name" {
  default = "ip-nadian"
}

# Tarjeta de red virtual que conecta la VM con la subnet y la IP pública
variable "nic_name" {
  default = "nic-nadian"
}

# Nombre de la máquina virtual Linux
variable "vm_name" {
  default = "vm-nadian"
}

# Nombre del disco del sistema operativo de la VM
variable "osdisk_name" {
  default = "osdisk-nadian"
}

# Prefijo del nombre del ACR; se le añade un sufijo aleatorio para garantizar unicidad global
variable "acr_name_prefix" {
  default = "acrnadian"
}

# Nombre del clúster de Kubernetes gestionado (AKS)
variable "aks_name" {
  default = "aks-nadian"
}