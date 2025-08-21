@description('VNet name')
param vnetName string

@description('Address prefix')
param vnetAddressPrefix string

@description('Web Subnet Name')
param subnet1Name string

@description('Web Subnet Prefix')
param subnet1Prefix string

@description('DB Subnet Name')
param subnet2Name string

@description('DB Subnet Prefix')
param subnet2Prefix string

@description('Location for all resources.')
param location string

resource vnet 'Microsoft.Network/virtualNetworks@2021-08-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [vnetAddressPrefix]
    }
    subnets: [
      {
        name: subnet1Name
        properties: {
          addressPrefix: subnet1Prefix
          delegations: [
            {
              name: 'webAppDelegation'
              properties: {
                serviceName: 'Microsoft.Web/serverFarms'
              }
            }
          ]
        }
      }
      {
        name: subnet2Name
        properties: {
          addressPrefix: subnet2Prefix
        }
      }
    ]
  }
}

output webSubnetId string = vnet.properties.subnets[0].id
output dbSubnetId string = vnet.properties.subnets[1].id
