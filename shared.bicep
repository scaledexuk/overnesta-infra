// Shared platform layer used by every Overnesta line of business
// (rental manager, check-in). Deploy this before any app.
targetScope = 'subscription'

import {
  sharedWorkload
  resourceGroupName
  containerAppsEnvironmentName
  logAnalyticsName
  serviceBusName
  defaultTags
} from 'naming.bicep'

@allowed(['dev', 'test', 'prod'])
param env string

param location string = 'uksouth'

param tags object = {}

@description('Globally unique, alphanumeric name of the shared container registry.')
param containerRegistryName string

@description('Log Analytics daily ingestion cap in GB. Use \'-1\' for no cap.')
param logDailyQuotaGb string = '0.1'

@description('Service Bus queues owned by Rental Manager.')
param rentalManagerQueues string[] = []

var allTags = union(tags, defaultTags(sharedWorkload, env))

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName(sharedWorkload, env, location)
  location: location
  tags: allTags
}

module containerAppsEnvironment 'modules/container-apps-environment.bicep' = {
  name: 'containerAppsEnvironmentDeploy'
  scope: rg
  params: {
    name: containerAppsEnvironmentName(sharedWorkload, env)
    logAnalyticsName: logAnalyticsName(sharedWorkload, env)
    dailyQuotaGb: logDailyQuotaGb
    location: location
    tags: allTags
  }
}

module serviceBus 'modules/service-bus.bicep' = {
  name: 'serviceBusDeploy'
  scope: rg
  params: {
    name: serviceBusName(sharedWorkload, env)
    location: location
    tags: allTags
  }
}

module rentalManagerQueuesDeployment 'modules/service-bus-queues.bicep' = if (!empty(rentalManagerQueues)) {
  name: 'rentalmgr-serviceBusQueuesDeploy'
  scope: rg
  params: {
    namespaceName: serviceBusName(sharedWorkload, env)
    queueNames: rentalManagerQueues
  }
  dependsOn: [
    serviceBus
  ]
}

module containerRegistry 'modules/container-registry.bicep' = {
  name: 'containerRegistryDeploy'
  scope: rg
  params: {
    name: containerRegistryName
    location: location
    tags: allTags
  }
}

output resourceGroupName string = rg.name
output containerAppsEnvironmentId string = containerAppsEnvironment.outputs.environmentId
output serviceBusNamespaceName string = serviceBus.outputs.name
output containerRegistryLoginServer string = containerRegistry.outputs.loginServer
