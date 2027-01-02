# Azure Storage Infrastructure Lab

## Overview

This project demonstrates how to consume a reusable Terraform module
to provision Azure storage infrastructure.

The root module creates an Azure resource group and calls the reusable
storage account module located in `modules/storage-account/`.

## Architecture

```mermaid
flowchart TD
    A[Terraform Root Module] --> B[Azure Resource Group]
    A --> C[Storage Account Child Module]
    B -->|Resource group name and location| C
    C --> D[Azure Storage Account]
    D --> E[Child Module Outputs]
    E --> F[Root Module Outputs]
```

## Infrastructure

| Resource | Configuration |
|----------|---------------|
| Resource Group | rg-storage-lab |
| Azure Region | West US |
| Storage Account | Configurable name |
| Account Kind | StorageV2 |
| Account Tier | Standard |
| Replication | LRS |
| Access Tier | Hot |
| Blob Retention | 30 days |
| Container Retention | 30 days |

## Prerequisites

- An Azure subscription.
- Azure CLI installed.
- Terraform 1.16.0.
- AzureRM provider 5.16.0.
- Appropriate Azure resource deployment permissions.
- Access to an existing Azure Blob Storage Terraform backend.

Update the backend configuration in `main.tf` to match your
own Terraform state storage resources before initialization.

## Terraform Remote State

This project uses the AzureRM backend to maintain Terraform state
in Azure Blob Storage.

State key:

`storage/terraform.tfstate`

The backend storage account is managed separately from the
infrastructure provisioned by this project.

Microsoft Entra ID authentication is used to access the backend.
The deploying identity requires appropriate blob data permissions.

## Deployment

### 1. Authenticate to Azure

```powershell
az login
az account show --output table
```

Confirm that the selected subscription is the intended lab subscription.

### 2. Initialize Terraform

From the repository root:

```powershell
cd projects/azure-storage-lab
terraform init
```

### 3. Validate Configuration

```powershell
terraform fmt -check
terraform validate
```

### 4. Generate an Execution Plan

Set a globally unique storage account name.

```powershell
$storageName = "exampleuniquestorage01"

terraform plan -var="storage_account_name=$storageName" -out=tfplan
```

Review the saved plan:

```powershell
terraform show tfplan
```

Expected initial plan:

Plan: 2 to add, 0 to change, 0 to destroy.

### 5. Deploy Infrastructure

```powershell
terraform apply tfplan
```

### 6. Verify Terraform State and Outputs

```powershell
terraform state list
terraform output
```

Expected resource addresses:

```text
azurerm_resource_group.rg
module.storage_account.azurerm_storage_account.this
```

## Idempotency Testing

After successful deployment, run another Terraform plan:

```powershell
terraform plan -var="storage_account_name=$storageName"
```

Expected result:

```text
No changes. Your infrastructure matches the configuration.
```

This verifies that the deployed infrastructure matches the
desired Terraform configuration at the time of the test.

## Azure CLI Verification

Verify the actual deployed storage account configuration.

```powershell
az storage account show `
  --name $storageName `
  --resource-group rg-storage-lab `
  --query "{Name:name,Location:location,Kind:kind,SKU:sku.name,TLS:minimumTlsVersion,HTTPSOnly:enableHttpsTrafficOnly,PublicBlobAccess:allowBlobPublicAccess}" `
  --output table
```

Verify blob and container retention:

```powershell
az storage account blob-service-properties show `
  --account-name $storageName `
  --resource-group rg-storage-lab `
  --query "{BlobRetention:deleteRetentionPolicy.days,ContainerRetention:containerDeleteRetentionPolicy.days}" `
  --output table
```

## Test Results

| Test | Result |
|------|--------|
| Terraform initialization | Passed |
| Terraform validation | Passed |
| Infrastructure deployment | Passed |
| Root and child module integration | Passed |
| Terraform state verification | Passed |
| Module outputs | Passed |
| Idempotency | No changes |
| Security configuration | Verified |
| Blob soft-delete retention | 30 days verified |
| Container soft-delete retention | 30 days verified |
| Infrastructure destruction | Passed |

## Destroy Infrastructure

Generate and review a saved destruction plan:

```powershell
terraform plan -destroy -var="storage_account_name=$storageName" -out=tfdestroyplan

terraform show tfdestroyplan
```

Confirm that the resource group contains only disposable lab
resources and that no data needs to be retained.

Apply the destruction plan:

```powershell
terraform apply tfdestroyplan
```

Verify cleanup:

```powershell
terraform state list
az group exists --name rg-storage-lab
```

The state list should be empty, and the resource group should
no longer exist.

Remove temporary plan files:

```powershell
Remove-Item tfplan,tfdestroyplan -ErrorAction SilentlyContinue
```

Do not commit saved plan files, Terraform state files,
credentials, or the local `.terraform/` directory to Git.

## Lessons Learned

- Reusable Terraform child modules separate infrastructure
  implementation from deployment-specific configuration.
- Input variables define a module's interface.
- Module outputs expose resource attributes to calling modules.
- Resource references establish implicit dependencies.
- Terraform builds a dependency graph to determine creation
  and destruction order.
- Remote state provides persistent resource tracking and
  state locking.
- Independent Azure CLI verification helps confirm deployed
  infrastructure matches the intended configuration.

## Related Module

[Azure Storage Account Terraform Module](../../modules/storage-account/)