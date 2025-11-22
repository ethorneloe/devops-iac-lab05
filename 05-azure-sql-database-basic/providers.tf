terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  backend "azurerm" {
    key = "sql-db-${var.environment}.tfstate"
  }
}

provider "azurerm" {
  features {}
}
