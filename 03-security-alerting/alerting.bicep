param location string
param alertEmail string

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'log-lab-alerting'
  location: location
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: 30
    workspaceCapping: { dailyQuotaGb: 1 }
  }
}

resource actionGroup 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: 'ag-lab-email'
  location: 'global'
  properties: {
    enabled: true
    groupShortName: 'LabAlert'
    emailReceivers: [
      {
        name: 'admin'
        emailAddress: alertEmail
        useCommonAlertSchema: true
      }
    ]
  }
}

resource ruleChanged 'Microsoft.Insights/activityLogAlerts@2020-10-01' = {
  name: 'alert-firewall-rule-changed'
  location: 'global'
  properties: {
    enabled: true
    description: 'Someone added or changed a network security group rule.'
    scopes: [subscription().id]
    condition: {
      allOf: [
        { field: 'category', equals: 'Administrative' }
        { field: 'operationName', equals: 'Microsoft.Network/networkSecurityGroups/securityRules/write' }
        { field: 'status', equals: 'Succeeded' }
      ]
    }
    actions: { actionGroups: [{ actionGroupId: actionGroup.id }] }
  }
}

// A test target. It is not attached to anything, so opening it exposes nothing.
resource testNsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-alert-test'
  location: location
}

output workspaceId string = workspace.id
