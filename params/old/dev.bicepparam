using '../main.bicep'

param env = 'dev'
param location = 'uksouth'

// Existing registry, created before it was managed by Bicep.
param containerRegistryName = 'rentalmanager'

// Used by FileProcessor (Src/FileProcessor) in the rental-manager repo.
param rentalManagerQueues = [
  'sbq-file-processing-request'
  'sbq-file-processing-response'
]

param tags = {
  owner: 'emsto'
}
