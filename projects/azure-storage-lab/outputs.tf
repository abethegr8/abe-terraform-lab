output "storage_account_id" {
  description = "Resource ID of the deployed storage account"
  value       = module.storage_account.id
}

output "storage_account_name" {
  description = "Name of the deployed storage account"
  value       = module.storage_account.name
}

output "blob_endpoint" {
  description = "Primary Blob service endpoint"
  value       = module.storage_account.primary_blob_endpoint
}

output "file_endpoint" {
  description = "Primary Azure FIles Service Endpoint."
  value       = module.storage_account.primary_file_endpoint
}