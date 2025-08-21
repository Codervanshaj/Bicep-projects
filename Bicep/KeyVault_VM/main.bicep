@description('location')
param location string= resourceGroup().location

param objectId string

@description('Name of the Key Vault')
param keyVaultName string

@description('Name of the secret to store VM password')
param secretName string

@secure()
param adminPassword string


resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: keyVaultName
  location: location
  
  properties: {
    enabledForTemplateDeployment: true
    tenantId: subscription().tenantId
    accessPolicies: [
      {
        tenantId: subscription().tenantId
        objectId: objectId
        permissions: {
          secrets: [
            'get'
            'set'
            'list'
          ]
        }
      }
    ]
    sku: {
      family: 'A'
      name: 'premium'
    }
    networkAcls: {
      defaultAction: 'Allow'
      bypass: 'AzureServices'
    }    
  }
}

resource keyVaultName_secret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: secretName
  properties: {
    value: adminPassword
  }
}


module vm './vm.bicep' =   {
  name: 'vmDeployment'
  params: {
    vmName: 'myVM'
    location: location
    adminUsername: 'azureuser'
    adminPassword: keyVault.getSecret(secretName)
    
  }
}

