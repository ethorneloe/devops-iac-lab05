# SQL Server FQDN
output "sql_server_fqdn" {
  description = "Fully Qualified Domain Name of the SQL Server"
  value       = azurerm_mssql_server.sql_server.fully_qualified_domain_name
}

# Database Name
output "database_name" {
  description = "Name of the SQL Database"
  value       = azurerm_mssql_database.sql_db.name
}

# SQL Server Name
output "sql_server_name" {
  description = "Name of the SQL Server"
  value       = azurerm_mssql_server.sql_server.name
}

# ADO.NET Connection String
output "ado_net_connection_string" {
  description = "ADO.NET connection string for the database"
  value       = "Server=tcp:${azurerm_mssql_server.sql_server.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.sql_db.name};Persist Security Info=False;User ID=${var.sql_admin_username};Password=${var.sql_admin_password};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
  sensitive   = true
}

# JDBC Connection String
output "jdbc_connection_string" {
  description = "JDBC connection string for the database"
  value       = "jdbc:sqlserver://${azurerm_mssql_server.sql_server.fully_qualified_domain_name}:1433;database=${azurerm_mssql_database.sql_db.name};user=${var.sql_admin_username}@${azurerm_mssql_server.sql_server.name};password=${var.sql_admin_password};encrypt=true;trustServerCertificate=false;hostNameInCertificate=*.database.windows.net;loginTimeout=30;"
  sensitive   = true
}

# Resource Group Name
output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.rg_sql.name
}
