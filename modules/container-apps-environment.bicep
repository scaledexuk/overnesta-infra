@description('Container Apps environment name, e.g. cae-overnesta-dev')
param name string

@description('Log Analytics workspace name, e.g. log-overnesta-dev')
param logAnalyticsName string

@description('Daily ingestion cap in GB, as a string so decimals work. \'-1\' = no cap.')
param dailyQuotaGb string = '0.1'

param location string = resourceGroup().location

param tags object = {}

resource logAnalytics 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: logAnalyticsName
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
    workspaceCapping: {
      dailyQuotaGb: json(dailyQuotaGb)
    }
  }
}

resource environment 'Microsoft.App/managedEnvironments@2026-07-01' = {
  name: name
  location: location
  tags: tags
  properties: {
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: logAnalytics.properties.customerId
        sharedKey: logAnalytics.listKeys().primarySharedKey
      }
    }
  }
}

output environmentId string = environment.id
output logAnalyticsId string = logAnalytics.id
