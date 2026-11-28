targetScope = 'subscription'

@allowed(['dev', 'test', 'prod'])
param env string

param location string = 'uksouth'
param tags object = {}

@description('Globally unique, alphanumeric name of the shared container registry.')
param containerRegistryName string

@description('Service Bus queues owned by Rental Manager in the shared namespace.')
param rentalManagerQueues string[]

module shared 'shared.bicep' = {
  name: '${deployment().name}-shared'
  params: {
    env: env
    location: location
    tags: tags
    containerRegistryName: containerRegistryName
    rentalManagerQueues: rentalManagerQueues
  }
}

module guestCheckIn 'app.bicep' = {
  name: '${deployment().name}-checkin'
  params: {
    workload: 'overnesta-checkin'
    env: env
    location: location
    tags: tags
  }
  dependsOn: [
    shared
  ]
}

module rentalManager 'app.bicep' = {
  name: '${deployment().name}-rentalmgr'
  params: {
    workload: 'rentalmgr'
    env: env
    location: location
    tags: tags
  }
  dependsOn: [
    shared
  ]
}
