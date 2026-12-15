terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  resource_provider_registrations = "none"
}

resource "azurerm_resource_group" "apartmentcare" {
  name     = "rg-apartmentcare"
  location = "East Asia"

  tags = {
    project     = "ApartmentCare"
    environment = "Development"
  }
}

resource "azurerm_container_app_environment" "apartmentcare" {
  name                = "cae-apartmentcare"
  location            = azurerm_resource_group.apartmentcare.location
  resource_group_name = azurerm_resource_group.apartmentcare.name

  lifecycle {
    ignore_changes = [workload_profile]
  }
}

resource "azurerm_container_app" "frontend" {
  name                         = "aca-apartmentcare-frontend"
  container_app_environment_id = azurerm_container_app_environment.apartmentcare.id
  resource_group_name          = azurerm_resource_group.apartmentcare.name
  revision_mode                = "Single"

  template {
    min_replicas = 0
    max_replicas = 1

    container {
      name   = "frontend"
      image  = "pamudithilhara/apartmentcare-frontend:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }

  ingress {
    external_enabled = true
    target_port      = 80
    transport        = "auto"

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}
resource "azurerm_storage_account" "mongodb" {
  name                     = "acdata1796375124"
  resource_group_name      = azurerm_resource_group.apartmentcare.name
  location                 = azurerm_resource_group.apartmentcare.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  tags = {
    project     = "ApartmentCare"
    environment = "Development"
  }
}
resource "azurerm_storage_share" "mongodb" {
  name               = "mongodb-data"
  storage_account_id = azurerm_storage_account.mongodb.id
  quota              = 10
}
resource "azurerm_container_app_environment" "standard" {
  name                = "cae-apartmentcare-standard"
  location            = azurerm_resource_group.apartmentcare.location
  resource_group_name = azurerm_resource_group.apartmentcare.name

  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }

  tags = {
    project     = "ApartmentCare"
    environment = "Development"
  }
}

resource "azurerm_container_app_environment" "workload" {
  name                = "cae-apartmentcare-wp"
  location            = azurerm_resource_group.apartmentcare.location
  resource_group_name = azurerm_resource_group.apartmentcare.name

  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }

  tags = {
    project     = "ApartmentCare"
    environment = "Development"
  }
}

resource "azurerm_container_app" "mongodb" {
  name                         = "aca-apartmentcare-mongodb"
  container_app_environment_id = azurerm_container_app_environment.workload.id
  resource_group_name          = azurerm_resource_group.apartmentcare.name
  revision_mode                = "Single"

  template {
    min_replicas = 1
    max_replicas = 1

    container {
      name   = "aca-apartmentcare-mongodb"
      image  = "mongo:7.0"
      cpu    = 0.5
      memory = "1Gi"

      env {
        name  = "MONGO_INITDB_ROOT_USERNAME"
        value = "admin"
      }

      env {
        name        = "MONGO_INITDB_ROOT_PASSWORD"
        secret_name = "mongodb-root-password"
      }
    }
  }

  ingress {
    external_enabled = false
    target_port      = 27017
    exposed_port     = 27017
    transport        = "tcp"

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  lifecycle {
    ignore_changes = all
  }
}

resource "azurerm_container_app" "backend" {
  name                         = "aca-apartmentcare-backend"
  container_app_environment_id = azurerm_container_app_environment.workload.id
  resource_group_name          = azurerm_resource_group.apartmentcare.name
  revision_mode                = "Single"

  template {
    min_replicas = 1
    max_replicas = 1

    container {
      name   = "aca-apartmentcare-backend"
      image  = "githmikj/apartmentcare-backend:latest"
      cpu    = 0.5
      memory = "1Gi"

      env {
        name  = "PORT"
        value = "5000"
      }

      env {
        name        = "MONGO_URI"
        secret_name = "mongo-uri"
      }

      env {
        name        = "JWT_SECRET"
        secret_name = "jwt-secret"
      }

      env {
        name  = "FRONTEND_URL"
        value = "https://aca-apartmentcare-frontend.livelysmoke-c448dd11.eastasia.azurecontainerapps.io"
      }
    }
  }

  ingress {
    external_enabled = true
    target_port      = 5000
    transport        = "auto"

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  lifecycle {
    ignore_changes = all
  }
}
