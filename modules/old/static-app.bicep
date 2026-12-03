@description('Static Web App name, e.g. stapp-rentalmgr-dev')
param name string

@description('Static Web Apps is only offered in some regions (westeurope is the closest to uksouth).')
param location string = 'westeurope'

param tags object = {}

@allowed(['Free', 'Standard'])
param sku string = 'Free'

resource staticSite 'Microsoft.Web/staticSites@2024-04-01' = {
  name: name
  location: location
  tags: tags
  sku: {
    name: sku
    tier: sku
  }
  properties: {}
}

output id string = staticSite.id
output defaultHostname string = staticSite.properties.defaultHostname
