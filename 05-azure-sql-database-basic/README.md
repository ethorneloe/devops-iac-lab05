# Lab 05: Azure SQL Database (Basic)

## Overview

This lab demonstrates how to use Terraform to create and manage an Azure SQL Database infrastructure, including:
- Azure SQL Server
- SQL Database with Basic/S0 SKU
- Firewall rules to control access

## Learning Objectives

By the end of this lab, you will be able to:
1. Create an Azure SQL Server using Terraform
2. Deploy an Azure SQL Database with specific SKU settings
3. Configure firewall rules to allow client access
4. Connect to the database using SQL client tools
5. Understand SQL Server security best practices

## Prerequisites

- Azure CLI installed and authenticated
- Terraform installed (version >= 1.0)
- Azure Storage Account for backend state (from previous labs)
- SQL client tool (Azure Data Studio, VS Code SQL extension, or SSMS)
- Your public IP address

## Architecture

```
Azure Resource Group
├── Azure SQL Server
│   ├── SQL Database (S0 SKU)
│   └── Firewall Rules
│       └── Allow Client IP
```

## Lab Instructions

### Step 1: Find Your Public IP Address

Before starting, you need to know your public IP address to configure the firewall:

```bash
# On Linux/Mac
curl ifconfig.me

# On Windows (PowerShell)
(Invoke-WebRequest -Uri "https://api.ipify.org").Content
```

Make note of this IP address - you'll need it in the next step.

### Step 2: Configure Variables

Copy the example variables file and customize it:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your values:

```hcl
project_name = "tf-sql-demo"
location     = "australiaeast"
environment  = "dev"

# SQL Server Configuration
sql_admin_username = "sqladminuser"
sql_admin_password = "YourStrongPassword123!"  # Use a strong password!

# Replace with your actual public IP from Step 1
allowed_ip_address = "203.0.113.42"
```

**Important Security Notes:**
- Use a strong password with at least 8 characters, including uppercase, lowercase, numbers, and special characters
- Never commit `terraform.tfvars` to version control (it should be in `.gitignore`)
- The `allowed_ip_address` should be your actual public IP, not `0.0.0.0`

### Step 3: Configure Backend

Before initializing, configure your backend in `providers.tf` or create a `backend.hcl` file:

Create `backend.hcl`:

```hcl
resource_group_name  = "your-terraform-rg"
storage_account_name = "yourterraformsa"
container_name       = "tfstate"
```

### Step 4: Initialize Terraform

Initialize Terraform with the backend configuration:

```bash
terraform init -backend-config=backend.hcl
```

### Step 5: Review the Execution Plan

Review what Terraform will create:

```bash
terraform plan
```

You should see:
- 1 Resource Group
- 1 SQL Server
- 1 SQL Database
- 1 Firewall Rule

### Step 6: Apply the Configuration

Create the resources:

```bash
terraform apply
```

Type `yes` when prompted.

The deployment will take approximately 5-10 minutes.

### Step 7: Retrieve Connection Information

After the apply completes, get the connection details:

```bash
# View all outputs
terraform output

# Get specific values
terraform output sql_server_fqdn
terraform output database_name

# View connection string (marked as sensitive)
terraform output -raw ado_net_connection_string
```

### Step 8: Connect to the Database

#### Option A: Using Azure Data Studio

1. Download and install [Azure Data Studio](https://docs.microsoft.com/en-us/sql/azure-data-studio/download)
2. Click "New Connection"
3. Enter the following details:
   - **Server:** (use the value from `terraform output sql_server_fqdn`)
   - **Authentication type:** SQL Login
   - **User name:** (your `sql_admin_username`)
   - **Password:** (your `sql_admin_password`)
   - **Database:** (use the value from `terraform output database_name`)
   - **Encrypt:** True
4. Click "Connect"

#### Option B: Using VS Code with SQL Extension

1. Install the "SQL Server (mssql)" extension
2. Press `Ctrl+Shift+P` (or `Cmd+Shift+P` on Mac)
3. Type "MSSQL: Connect"
4. Create a new connection profile with the details from Step 7

#### Option C: Using Azure Portal Query Editor

1. Go to [Azure Portal](https://portal.azure.com)
2. Navigate to your SQL Database
3. Click "Query editor" in the left menu
4. Login with your SQL credentials
5. You can now run queries directly in the browser

### Step 9: Test the Database

Once connected, run a simple test query:

```sql
-- Check SQL Server version
SELECT @@VERSION;

-- Create a test table
CREATE TABLE Students (
    StudentID INT PRIMARY KEY IDENTITY(1,1),
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    Email NVARCHAR(100)
);

-- Insert sample data
INSERT INTO Students (FirstName, LastName, Email)
VALUES
    ('John', 'Doe', 'john.doe@example.com'),
    ('Jane', 'Smith', 'jane.smith@example.com');

-- Query the data
SELECT * FROM Students;
```

### Step 10: Explore the Azure Portal

1. Navigate to the Azure Portal
2. Go to your Resource Group
3. Click on the SQL Server resource
4. Explore the following:
   - **Firewalls and virtual networks:** See your firewall rule
   - **SQL databases:** View your database
   - **Auditing:** Explore security features

## Optional Exercises

### Exercise 1: Change the Database SKU

1. In `main.tf`, modify the `azurerm_mssql_database` resource:
   ```hcl
   sku_name = "Basic"  # Change from S0 to Basic
   max_size_gb = 2
   ```

2. Run `terraform plan` to see the changes
3. Run `terraform apply` to apply them

Note the differences in cost and performance.

### Exercise 2: Create a Second Database

1. Add a new database resource in `main.tf`:
   ```hcl
   resource "azurerm_mssql_database" "sql_db_test" {
     name           = "sqldb-${var.project_name}-test-${var.environment}"
     server_id      = azurerm_mssql_server.sql_server.id
     collation      = "SQL_Latin1_General_CP1_CI_AS"
     license_type   = "LicenseIncluded"
     max_size_gb    = 2
     sku_name       = "Basic"
     zone_redundant = false
   }
   ```

2. Add an output for the new database
3. Apply the changes

### Exercise 3: Add Azure Services Firewall Rule

1. In `main.tf`, uncomment the Azure Services firewall rule
2. Apply the changes
3. Understand when this rule is needed (e.g., for Azure Functions, App Services)

### Exercise 4: Enable Advanced Security Features

Add threat detection to your SQL Server:

```hcl
resource "azurerm_mssql_server_security_alert_policy" "sql_security" {
  resource_group_name = azurerm_resource_group.rg_sql.name
  server_name         = azurerm_mssql_server.sql_server.name
  state               = "Enabled"
}
```

## Common Issues and Troubleshooting

### Issue 1: Cannot Connect to Database

**Error:** "Client with IP address 'x.x.x.x' is not allowed to access the server"

**Solution:**
- Verify your public IP hasn't changed (`curl ifconfig.me`)
- Update `allowed_ip_address` in `terraform.tfvars`
- Run `terraform apply` to update the firewall rule

### Issue 2: Authentication Failed

**Error:** "Login failed for user 'sqladminuser'"

**Solution:**
- Verify you're using the correct username and password
- Check that you're connecting to the correct server FQDN
- Ensure the password meets Azure's complexity requirements

### Issue 3: Backend Initialization Fails

**Error:** "Error configuring the backend"

**Solution:**
- Verify your storage account exists
- Check that you have permissions to access the storage account
- Ensure the container name is correct

## Resource Naming Convention

This lab uses the following naming convention:

- Resource Group: `rg-{project_name}-{environment}`
- SQL Server: `sql-{project_name}-{environment}`
- SQL Database: `sqldb-{project_name}-{environment}`

## Cost Considerations

The resources created in this lab will incur Azure costs:

- **SQL Server:** No direct cost (charged by database)
- **SQL Database (S0):** Approximately $15 USD/month
- **SQL Database (Basic):** Approximately $5 USD/month

To minimize costs:
1. Destroy resources when not in use: `terraform destroy`
2. Use Basic tier for learning/testing
3. Consider using Azure Free Account credits

## Cleanup

When you're finished with the lab, destroy the resources:

```bash
terraform destroy
```

Type `yes` when prompted.

Verify in the Azure Portal that all resources have been deleted.

## Additional Resources

- [Azure SQL Database Documentation](https://docs.microsoft.com/en-us/azure/azure-sql/database/)
- [Terraform Azure SQL Database](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/mssql_database)
- [Azure SQL Database Pricing](https://azure.microsoft.com/en-us/pricing/details/sql-database/)
- [SQL Server Connection Strings](https://www.connectionstrings.com/sql-server/)

## Next Steps

After completing this lab, you can:
1. Explore Azure SQL Database elastic pools
2. Implement automated backups and point-in-time restore
3. Set up geo-replication for disaster recovery
4. Integrate with Azure Key Vault for credential management
5. Implement private endpoints for enhanced security
