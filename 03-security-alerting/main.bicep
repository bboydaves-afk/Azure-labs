// Lab 3: get an email when anyone in the subscription changes a firewall rule.
targetScope = 'subscription'

param location string
param resourceGroupName string = 'rg-lab-alerting'

@description('Email address that receives the alert.')
param alertEmail string

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
}

module alerting 'alerting.bicep' = {
  scope: rg
  params: {
    location: location
    alertEmail: alertEmail
  }
}

// Keep a searchable copy of every administrative and policy event.
resource activityLog 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'lab-activity-to-logs'
  properties: {
    workspaceId: alerting.outputs.workspaceId
    logs: [
      { category: 'Administrative', enabled: true }
      { category: 'Security', enabled: true }
      { category: 'Policy', enabled: true }
    ]
  }
}
