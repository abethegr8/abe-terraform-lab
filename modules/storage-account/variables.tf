variable "name" {
  description = "Globally unique name of the Azure Storage Account"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "The name must contain 3-24 lowercase letters or numbers."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group in which to create the storage account will be deployed"
  type        = string
}

variable "location" {
  description = "Location where the storage account will be deployed"
  type        = string
}

variable "account_replication_type" {
  description = "Replication type for the storage account"
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.account_replication_type)
    error_message = "Invalid Storage account replication type."
  }
}

variable "access_tier" {
  description = "Access tier for the storage account"
  type        = string
  default     = "Hot"

  validation {
    condition     = contains(["Hot", "Cool", "Cold"], var.access_tier)
    error_message = "The access tier must be one of Hot, Cool, or Cold."
  }
}

variable "tags" {
  description = "Tags assigned to the storage account."
  type        = map(string)
  default     = {}
}

variable "blob_retention_days" {
  description = "Number of days to retain blobs in the storage account."
  type        = number
  default     = 30

  validation {
    condition     = (var.blob_retention_days >= 1 && var.blob_retention_days <= 365 && floor(var.blob_retention_days) == var.blob_retention_days)
    error_message = "Blob retention days must be at least 1 and at most 365 ."
  }
}

variable "container_retention_days" {
  description = "Number of days to retain containers in the storage account."
  type        = number
  default     = 30

  validation {
    condition     = (var.container_retention_days >= 1 && var.container_retention_days <= 365 && floor(var.container_retention_days) == var.container_retention_days)
    error_message = "Container retention days must be at least 1 and at most 365 ."
  }
}