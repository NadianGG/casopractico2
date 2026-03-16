# Red virtual principal del proyecto con rango de IPs 10.0.0.0/16
resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

# Espera 30s tras crear la VNet para evitar errores 404 por consistencia eventual en la API de Azure
resource "time_sleep" "wait_for_vnet" {
  depends_on      = [azurerm_virtual_network.vnet]
  create_duration = "30s"
}

# Subnet con rango 10.0.1.0/24 donde se aloja la VM
resource "azurerm_subnet" "subnet" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]

  depends_on = [time_sleep.wait_for_vnet]
}

# NSG con reglas de entrada para SSH (22), HTTP (80) y HTTPS (443)
# Necesario para que Ansible acceda por SSH y el portfolio sea accesible desde el navegador
resource "azurerm_network_security_group" "nsg" {
  name                = var.nsg_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  # Permite acceso SSH para administración remota y ejecución de playbooks Ansible
  security_rule {
    name                       = "allow-ssh"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
  # Permite tráfico HTTP para servir el portfolio en el puerto 80
  security_rule {
  name                       = "allow-http"
  priority                   = 1002
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "80"
  source_address_prefix      = "*"
  destination_address_prefix = "*"
  }
  # Permite tráfico HTTPS para el portfolio con SSL/TLS
  security_rule {
  name                       = "allow-https"
  priority                   = 1003
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "443"
  source_address_prefix      = "*"
  destination_address_prefix = "*"
  }
}

# Asocia el NSG a la subnet para que las reglas se apliquen al tráfico de la VM
resource "azurerm_subnet_network_security_group_association" "subnet_nsg" {
  subnet_id                 = azurerm_subnet.subnet.id
  network_security_group_id = azurerm_network_security_group.nsg.id

  # Refuerza el orden y evita lecturas tempranas del VNet/Subnet
  depends_on = [azurerm_subnet.subnet, azurerm_network_security_group.nsg]
}

# IP pública estática Standard; necesaria para que la VM tenga una dirección fija accesible desde internet
resource "azurerm_public_ip" "public_ip" {
  name                = var.public_ip_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# NIC que conecta la VM con la subnet y le asigna la IP pública estática
resource "azurerm_network_interface" "nic" {
  name                = var.nic_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic" # IP privada asignada automáticamente por Azure
    public_ip_address_id          = azurerm_public_ip.public_ip.id
  }

  depends_on = [azurerm_subnet_network_security_group_association.subnet_nsg]
}

# Genera un par de claves RSA 4096 bits en memoria para autenticación SSH sin contraseña
resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Guarda la clave privada PEM en la carpeta de Descargas para usarla con SSH y Ansible
resource "local_file" "private_key" {
  content  = tls_private_key.ssh_key.private_key_pem
  filename = "${pathexpand("~")}/Downloads/vm-nadian-key.pem"
}

# VM Linux (Ubuntu 22.04) que sirve como servidor del portfolio
resource "azurerm_linux_virtual_machine" "vm" {
  name                = var.vm_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_B2as_v2" # VM de bajo coste adecuada para workloads ligeras
  admin_username      = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.nic.id
  ]

  # Configura la clave pública SSH generada para autenticación del usuario azureuser
  admin_ssh_key {
    username   = "azureuser"
    public_key = tls_private_key.ssh_key.public_key_openssh
  }

  # Disco OS en HDD estándar; suficiente para el portfolio y reduce costes
  os_disk {
    name                 = var.osdisk_name
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Imagen oficial de Ubuntu Server 22.04 LTS de Canonical
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}
