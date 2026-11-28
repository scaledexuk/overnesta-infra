// Queues owned by one app, created inside the shared Service Bus namespace.

@description('Existing shared Service Bus namespace name')
param namespaceName string

param queueNames string[]

resource namespace 'Microsoft.ServiceBus/namespaces@2026-01-01' existing = {
  name: namespaceName
}

resource queues 'Microsoft.ServiceBus/namespaces/queues@2026-01-01' = [
  for queueName in queueNames: {
    parent: namespace
    name: queueName
  }
]
