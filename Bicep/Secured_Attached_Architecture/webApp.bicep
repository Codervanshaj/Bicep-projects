@description('Web app name.')
param webAppName string

@description('Location for all resources.')
param location string

@description('App Service Plan SKU')
@allowed([
  'S1'
  'S2'
  'S3'
  'P1v2'
  'P2v2'
  'P3v2'
  'P1'
  'P2'
  'P3'
  'P4'
])
param sku string

@description('Web Subnet Resource Id')
param subnetResourceId string

resource asp 'Microsoft.Web/serverfarms@2022-03-01' = {
  name: 'AppServicePlan-${webAppName}'
  location: location
  sku: {
    name: sku
  }
}

resource webApp 'Microsoft.Web/sites@2022-03-01' = {
  name: webAppName
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: asp.id
    httpsOnly: true
    virtualNetworkSubnetId: subnetResourceId
  }
}

output webAppId string = webApp.id
