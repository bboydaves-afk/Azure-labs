param allowedLocation string
param requiredTag string
param monthlyBudget int
param alertEmail string
param readerGroupId string
param budgetStart string

// IDs of policies and roles that are built in to Azure.
var allowedLocationsPolicy = 'e56962a6-4747-49cd-b67b-bf8b01975c4c'
var requireTagPolicy = '871b6d14-10aa-478d-b590-94f262ecfa99'
var readerRole = 'acdd72a7-3385-48ef-bd42-f606fba81ae7'

resource locationPolicy 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'allowed-locations'
  properties: {
    displayName: 'Lab: only allow the approved region'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', allowedLocationsPolicy)
    parameters: { listOfAllowedLocations: { value: [allowedLocation] } }
    nonComplianceMessages: [{ message: 'Use the approved region: ${allowedLocation}.' }]
  }
}

resource tagPolicy 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'require-tag'
  properties: {
    displayName: 'Lab: require the ${requiredTag} tag'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', requireTagPolicy)
    parameters: { tagName: { value: requiredTag } }
    nonComplianceMessages: [{ message: 'Add the ${requiredTag} tag so the cost can be tracked.' }]
  }
}

resource readers 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(readerGroupId)) {
  name: guid(resourceGroup().id, readerGroupId, readerRole)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', readerRole)
    principalId: readerGroupId
    principalType: 'Group'
  }
}

resource budget 'Microsoft.Consumption/budgets@2023-11-01' = {
  name: 'lab-monthly-budget'
  properties: {
    category: 'Cost'
    amount: monthlyBudget
    timeGrain: 'Monthly'
    timePeriod: { startDate: budgetStart }
    notifications: {
      spent80Percent: {
        enabled: true
        operator: 'GreaterThanOrEqualTo'
        threshold: 80
        thresholdType: 'Actual'
        contactEmails: [alertEmail]
      }
      forecast100Percent: {
        enabled: true
        operator: 'GreaterThanOrEqualTo'
        threshold: 100
        thresholdType: 'Forecasted'
        contactEmails: [alertEmail]
      }
    }
  }
}

resource lock 'Microsoft.Authorization/locks@2020-05-01' = {
  name: 'do-not-delete'
  properties: {
    level: 'CanNotDelete'
    notes: 'Remove this lock before cleaning up the lab.'
  }
  dependsOn: [locationPolicy, tagPolicy, budget]
}
