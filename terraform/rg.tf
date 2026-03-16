# Declara todos los providers necesarios con versiones fijas para evitar cambios inesperados
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100" # Provider oficial de Azure
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0" # Genera claves SSH RSA en local
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0" # Escribe ficheros en disco (ej: clave privada PEM)
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.10" # Introduce esperas controladas entre recursos
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0" # Genera sufijos únicos para nombres de recursos
    }
  }
}

# Configura el provider de Azure; features {} es obligatorio aunque se deje vacío
provider "azurerm" {
  features {}
}

# -----------------------------
# Resource Group
# -----------------------------
# Contenedor lógico que agrupa todos los recursos del proyecto en Azure
resource "azurerm_resource_group" "rg" {
  name     = var.rg_name
  location = var.location
}
