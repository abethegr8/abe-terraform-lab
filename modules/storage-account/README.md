# Azure Storage Account Terraform Module

## Overview

A reusable Terraform module for provisioning Microsoft Azure
general-purpose v2 (StorageV2) storage accounts with standardized
security controls, configurable replication, and data protection policies.

The module is designed to provide consistent storage account deployments
across multiple Terraform projects.

## Features

- Standard StorageV2 account deployment.
- Configurable replication and blob access tier.
- Typed input variables and input validation.
- Enforced HTTPS-only traffic.
- Minimum TLS version of 1.2.
- Disabled anonymous public blob access.
- Configurable blob and container soft-delete retention.
- Custom resource tagging.
- Outputs for integration with other Terraform modules.
- Infrastructure lifecycle managed through Terraform.

## Requirements

| Component | Version |
|-----------|---------|
| Terraform | >= 1.16.0 |
| AzureRM Provider | >= 5.16.0 |

Tested with Terraform 1.16.0 and AzureRM 5.16.0.

The calling root module must provide the AzureRM provider configuration,
authentication, and Terraform state backend.

## Usage

The following example assumes the calling root module is located
two directories below the repository root.

```hcl
module "storage_account" {
  source = "../../modules/storage-account"

  name                     = "exampleuniquestorage01"
  resource_group_name      = "rg-example"
  location                 = "westus"
  account_replication_type = "LRS"
  access_tier              = "Hot"
  blob_retention_days      = 30
  container_retention_days = 30

  tags = {
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}
```

The resource group must already exist or be created by the calling
root module. The storage account name must be globally unique.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| name | Globally unique storage account name | string | — | Yes |
| resource_group_name | Target resource group | string | — | Yes |
| location | Azure deployment region | string | — | Yes |
| account_replication_type | Storage replication strategy | string | LRS | No |
| access_tier | Default blob access tier | string | Hot | No |
| blob_retention_days | Blob soft-delete retention in days | number | 30 | No |
| container_retention_days | Container soft-delete retention in days | number | 30 | No |
| tags | Resource tags | map(string) | {} | No |

## Outputs

| Name | Description |
|------|-------------|
| id | Azure resource ID of the storage account |
| name | Storage account name |
| primary_blob_endpoint | Primary Blob service endpoint |
| primary_file_endpoint | Primary Azure Files service endpoint |

Outputs can be consumed by other resources and modules.

For example:

```hcl
output "storage_account_id" {
  value = module.storage_account.id
}
```

## Security Baseline

| Control | Configuration |
|---------|---------------|
| Minimum TLS version | TLS 1.2 |
| HTTPS-only traffic | Enabled |
| Anonymous public blob access | Disabled |
| Blob soft delete | Enabled, 30 days by default |
| Container soft delete | Enabled, 30 days by default |

This initial module does not enforce private networking or disable
shared-key authentication. These controls should be evaluated before
production deployment.

Storage account access keys and connection strings are intentionally
not exposed as module outputs.

Terraform state must still be protected because it may contain
sensitive resource attributes.

## Validation

The module was tested through the Azure Storage Lab project.

- Terraform formatting and validation.
- Successful infrastructure plan and apply.
- Idempotency verified through a subsequent Terraform plan.
- Security configuration independently verified using Azure CLI.
- Blob and container retention policies verified using Azure CLI.
- Successful infrastructure destruction.

## Future Enhancements

- Private endpoint integration.
- Storage firewall and network access configuration.
- Microsoft Entra ID-based data access.
- Diagnostic settings.
- Customer-managed encryption keys.
- Automated Terraform module tests.

## References

- [AzureRM Storage Account](https://registry.terraform.io/providers/hashicorp/azurerm/5.16.0/docs/resources/storage_account)
- [Terraform Modules](https://developer.hashicorp.com/terraform/language/modules)