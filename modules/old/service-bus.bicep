@description('Service Bus namespace name, e.g. sbn-overnesta-dev')
param name string

param location string = resourceGroup().location

param tags object = {}

@description('Basic has queues only. Standard is needed for topics (pub/sub between apps).')
@allowed(['Basic', 'Standard', 'Premium'])
param sku string = 'Basic'

resource namespace 'Microsoft.ServiceBus/namespaces@2026-01-01' = {
  name: name
  location: location
  tags: tags
  sku: {
    name: sku
    tier: sku
  }
}

output name string = namespace.name
output id string = namespace.id
