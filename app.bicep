// One template for every Overnesta line of business (rentalmgr, overnesta-checkin, ...).
// Each app gets its own resource group and runs on the shared platform from shared.bicep.
targetScope = 'subscription'

import {
  sharedWorkload
  resourceGroupName
  containerAppsEnvironmentName
  serviceBusName
  staticAppName
  containerAppName
  defaultTags
} from 'naming.bicep'

@description('Short workload name, e.g. rentalmgr or overnesta-checkin')
param workload string

@allowed(['dev', 'test', 'prod'])
param env string

param location string = 'uksouth'

@description('Static Web Apps is not offered in every region (not in uksouth).')
param staticAppLocation string = 'westeurope'

param tags object = {}

@description('Image for the API container app. Public placeholder until a real image is pushed.')
param containerImage string = 'mcr.microsoft.com/k8se/quickstart:latest'

@description('Port the container listens on. Quickstart = 80, .NET API = 8080.')
param containerTargetPort int = 80

@description('Service Bus queues this app owns, created in the shared namespace.')
param serviceBusQueues string[] = []

var allTags = union(tags, defaultTags(workload, env))

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName(workload, env, location)
  location: location
  tags: allTags
}

resource sharedRg 'Microsoft.Resources/resourceGroups@2024-03-01' existing = {
  name: resourceGroupName(sharedWorkload, env, location)
}

resource sharedEnvironment 'Microsoft.App/managedEnvironments@2026-07-01' existing = {
  name: containerAppsEnvironmentName(sharedWorkload, env)
  scope: sharedRg
}

module staticApp 'modules/static-app.bicep' = {
  name: 'staticAppDeploy'
  scope: rg
  params: {
    name: staticAppName(workload, env)
    location: staticAppLocation
    tags: allTags
  }
}

module containerApp 'modules/container-apps.bicep' = {
  name: 'containerAppDeploy'
  scope: rg
  params: {
    name: containerAppName(workload, env)
    location: location
    environmentId: sharedEnvironment.id
    image: containerImage
    targetPort: containerTargetPort
    tags: allTags
  }
}

module queues 'modules/service-bus-queues.bicep' = if (!empty(serviceBusQueues)) {
  // Deployment names are per resource group, so prefix with the workload to avoid
  // clashing with other apps deploying into the shared group.
  name: '${workload}-serviceBusQueuesDeploy'
  scope: sharedRg
  params: {
    namespaceName: serviceBusName(sharedWorkload, env)
    queueNames: serviceBusQueues
  }
}

output resourceGroupName string = rg.name
output staticAppHostname string = staticApp.outputs.defaultHostname
output containerAppUrl string = containerApp.outputs.url
