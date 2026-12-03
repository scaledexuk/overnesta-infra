// Single source of truth for Overnesta resource names and tags.
// Imported by shared.bicep and app.bicep so a rename can never drift between them.

@export()
@description('Workload name of the shared platform layer that every line of business runs on.')
var sharedWorkload = 'overnesta'

@export()
func resourceGroupName(workload string, env string, location string) string => 'rg-${workload}-${env}-${location}'

@export()
func containerAppsEnvironmentName(workload string, env string) string => 'cae-${workload}-${env}'

@export()
func logAnalyticsName(workload string, env string) string => 'log-${workload}-${env}'

@export()
func serviceBusName(workload string, env string) string => 'sbn-${workload}-${env}'

@export()
func staticAppName(workload string, env string) string => 'stapp-${workload}-${env}'

@export()
func containerAppName(workload string, env string) string => 'ca-${workload}-${env}'

@export()
func defaultTags(workload string, env string) object => {
  system: 'overnesta'
  workload: workload
  env: env
  managedBy: 'bicep'
}
