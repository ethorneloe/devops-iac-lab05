# Common Variables
variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "australiaeast"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

# SQL-Specific Variables
variable "sql_admin_username" {
  description = "Administrator username for SQL Server"
  type        = string
}

variable "sql_admin_password" {
  description = "Administrator password for SQL Server"
  type        = string
  sensitive   = true
}

variable "allowed_ip_address" {
  description = "IP address to allow through the firewall (use your public IP)"
  type        = string
  default     = "0.0.0.0"
}
