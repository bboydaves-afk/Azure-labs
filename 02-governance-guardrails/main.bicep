// Lab 2: rules that stop common mistakes before they are deployed.
targetScope = 'subscription'

@description('Region for the resource group. Also the only region allowed inside it.')
param location string

param resourceGroupName string = 'rg-lab-guardrails'

@description('Tag every resource must have.')
param requiredTag string = 'CostCenter'

@description('Monthly budget, in your billing currency.')
@minValue(1)
param monthlyBudget int = 10

@description('Email address for budget alerts.')
param alertEmail string

@description('Optional: object ID of an Entra group that gets read-only access.')
param readerGroupId string = ''

@description('First day of the current month. Leave the default.')
param budgetStart string = utcNow('yyyy-MM-01')

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: resourceGroupName
  location: location
}

module guardrails 'guardrails.bicep' = {
  scope: rg
  params: {
    allowedLocation: location
    requiredTag: requiredTag
    monthlyBudget: monthlyBudget
    alertEmail: alertEmail
    readerGroupId: readerGroupId
    budgetStart: budgetStart
  }
}
