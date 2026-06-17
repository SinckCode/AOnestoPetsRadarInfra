resource "azurerm_resource_group" "animalitos_rg" {
  name     = "612-animalitos-rg-${var.ENVIRONMENT}"
  location = var.LOCATION
}

resource "azurerm_application_insights" "animalitos_ai" {
  name                = "612-animalitos-api-telemetry-${var.ENVIRONMENT}"
  location            = var.LOCATION
  resource_group_name = azurerm_resource_group.animalitos_rg.name
  application_type    = "web"
}
