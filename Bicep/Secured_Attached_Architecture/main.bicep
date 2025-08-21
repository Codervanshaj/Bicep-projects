targetScope = 'subscription'

param location string = 'centralindia' // Change to a region that supports SQL and VNet integration
param rgName string = 'rg-test-ci-001'

module rg './resourceGroup.bicep' = {
  name: 'create-rg'
  params: {
    rgName: rgName
    rgLocation: location
  }
}

module vnet './Vnet.bicep' = {
  name: 'create-vnet'
  scope: resourceGroup(rgName)
  params: {
    vnetName: 'dev-vnet'
    vnetAddressPrefix: '10.0.0.0/16'
    subnet1Name: 'webSubnet'
    subnet1Prefix: '10.0.0.0/24'
    subnet2Name: 'dbSubnet'
    subnet2Prefix: '10.0.1.0/24'
    location: location
  }
}

module webapp './webApp.bicep' = {
  name: 'create-webapp'
  scope: resourceGroup(rgName)
  params: {
    webAppName: 'dev-web-app123'
    location: location
    sku: 'S1'
    subnetResourceId: vnet.outputs.webSubnetId
  }
}

module sql './sqlDB.bicep' = {
  name: 'create-sql-db'
  scope: resourceGroup(rgName)
  params: {
    sqlAdministratorLogin: 'sqladminuser'
    sqlAdministratorLoginPassword: 'P@ssw0rd1234'
    location: location
    subnetResourceId: vnet.outputs.dbSubnetId
  }
}
