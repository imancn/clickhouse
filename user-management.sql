-- ClickHouse User Management Script
-- This script provides comprehensive user management capabilities for ClickHouse
-- including creating, modifying, deleting users, managing roles, and setting permissions
-- 
-- Usage:
-- 1. Connect to ClickHouse as a user with access management privileges (default user)
-- 2. Run: clickhouse-client -h localhost -u default --password < user-management.sql
-- 3. Or copy-paste specific commands below into your ClickHouse client
--
-- Note: All passwords are SHA256 hashed for security

-- ==============================================
-- USER MANAGEMENT OVERVIEW
-- ==============================================
-- This section covers all aspects of ClickHouse user management:
-- 1. Password Management
-- 2. User Creation & Deletion
-- 3. Role Management
-- 4. Permission Management
-- 5. User Monitoring & Verification

-- ==============================================
-- PASSWORD MANAGEMENT
-- ==============================================
-- Change passwords for existing users

-- Change default super admin password
ALTER USER default IDENTIFIED BY 'your_new_password';

-- Change data-processor user password
ALTER USER `data-processor` IDENTIFIED BY 'your_new_data_processor_password';

-- Change metabase user password
ALTER USER metabase IDENTIFIED BY 'your_new_metabase_password';

-- Change power-bi user password
ALTER USER `power-bi` IDENTIFIED BY 'your_new_power_bi_password';

-- ==============================================
-- USER CREATION & DELETION
-- ==============================================
-- Create new users with different access levels

-- Create a new super admin user
CREATE USER admin_user IDENTIFIED BY 'admin_password_123!';
GRANT ALL ON *.* TO admin_user WITH GRANT OPTION;

-- Create a read-only user for reporting
CREATE USER reporter IDENTIFIED BY 'reporter_password_456!';
GRANT SELECT ON *.* TO reporter;

-- Create a user for specific database access
CREATE USER app_user IDENTIFIED BY 'app_password_789!';
GRANT SELECT, INSERT, UPDATE ON my_database.* TO app_user;

-- Create a user with time-limited access
CREATE USER temp_user IDENTIFIED BY 'temp_password_999!';
GRANT SELECT ON *.* TO temp_user;
-- Note: You can set TTL for temporary access using profiles

-- Delete users (use with caution!)
-- DROP USER temp_user;
-- DROP USER old_user;

-- ==============================================
-- ROLE MANAGEMENT
-- ==============================================
-- Create and manage roles for better permission organization

-- Create custom roles
CREATE ROLE data_analyst;
CREATE ROLE data_engineer;
CREATE ROLE readonly_user;

-- Grant permissions to roles
GRANT SELECT ON *.* TO data_analyst;
GRANT SELECT, INSERT, UPDATE, DELETE ON analytics.* TO data_engineer;
GRANT SELECT ON *.* TO readonly_user;

-- Assign roles to users
GRANT data_analyst TO metabase;
GRANT data_engineer TO `data-processor`;
GRANT readonly_user TO `power-bi`;

-- Show all roles
SELECT * FROM system.roles;

-- Show role grants
SHOW GRANTS FOR ROLE data_analyst;

-- ==============================================
-- PERMISSION MANAGEMENT
-- ==============================================
-- Fine-grained permission control

-- Grant specific database permissions
GRANT ALL ON production.* TO `data-processor`;
GRANT SELECT ON staging.* TO metabase;

-- Grant table-level permissions
GRANT SELECT, INSERT ON analytics.events TO app_user;
GRANT ALL ON analytics.users TO `data-processor`;

-- Grant column-level permissions (if supported)
-- GRANT SELECT(user_id, email) ON users.profiles TO reporter;

-- Revoke permissions
REVOKE ALL ON *.* FROM temp_user;
REVOKE INSERT ON analytics.* FROM metabase;

-- Show user permissions
SHOW GRANTS FOR `data-processor`;
SHOW GRANTS FOR metabase;

-- ==============================================
-- USER MONITORING & VERIFICATION
-- ==============================================
-- Monitor user activity and verify configurations

-- List all users with their details
SELECT 
    name,
    auth_type,
    host_ip,
    host_names,
    default_roles_all,
    default_roles_except,
    default_roles_list,
    grantees_any,
    grantees_list
FROM system.users 
ORDER BY name;

-- Check user activity
SELECT 
    user,
    count() as query_count,
    avg(query_duration_ms) as avg_duration_ms,
    max(query_duration_ms) as max_duration_ms
FROM system.query_log 
WHERE event_date = today()
GROUP BY user
ORDER BY query_count DESC;

-- Check current connections
SELECT 
    user,
    address,
    elapsed,
    query
FROM system.processes
WHERE user != 'system';

-- Check user quotas and limits
SELECT * FROM system.quotas;
SELECT * FROM system.quota_usage;

-- ==============================================
-- USER PROFILES & SETTINGS
-- ==============================================
-- Create and manage user profiles for consistent settings

-- Create a profile for analytics users
CREATE SETTINGS PROFILE analytics_profile
SETTINGS 
    max_memory_usage = 20000000000,
    max_execution_time = 300,
    max_threads = 8,
    readonly = 1;

-- Create a profile for data engineers
CREATE SETTINGS PROFILE engineer_profile
SETTINGS 
    max_memory_usage = 50000000000,
    max_execution_time = 600,
    max_threads = 16,
    readonly = 0;

-- Assign profiles to users
ALTER USER metabase SETTINGS PROFILE analytics_profile;
ALTER USER `data-processor` SETTINGS PROFILE engineer_profile;

-- Show all profiles
SELECT * FROM system.settings_profiles;

-- ==============================================
-- QUOTA MANAGEMENT
-- ==============================================
-- Set resource limits for users

-- Create quota for resource limits
CREATE QUOTA user_quota
FOR INTERVAL 1 HOUR MAX 
    QUERIES 1000,
    ERRORS 100,
    RESULT_ROWS 1000000,
    READ_ROWS 10000000,
    EXECUTION_TIME 3600
TO `data-processor`;

-- Create quota for analytics users
CREATE QUOTA analytics_quota
FOR INTERVAL 1 DAY MAX 
    QUERIES 10000,
    RESULT_ROWS 10000000,
    READ_ROWS 100000000,
    EXECUTION_TIME 7200
TO metabase, `power-bi`;

-- Show quotas
SELECT * FROM system.quotas;
SELECT * FROM system.quota_usage;

-- ==============================================
-- SECURITY BEST PRACTICES
-- ==============================================
-- 1. Use strong passwords (mix of letters, numbers, symbols)
-- 2. Change default passwords immediately after setup
-- 3. Use different passwords for different users
-- 4. Regularly rotate passwords in production
-- 5. Use roles for permission management instead of direct grants
-- 6. Apply least privilege principle (grant only necessary permissions)
-- 7. Monitor user activity through system.query_log
-- 8. Set appropriate quotas and resource limits
-- 9. Use profiles for consistent user settings
-- 10. Consider external authentication (LDAP, Kerberos) for enterprise

-- ==============================================
-- TROUBLESHOOTING
-- ==============================================
-- Common issues and solutions

-- If you can't connect after user changes:
-- 1. Check if ClickHouse is running: docker ps
-- 2. Check logs: docker logs clickhouse_prod
-- 3. Verify user exists: SELECT name FROM system.users;
-- 4. Check user privileges: SHOW GRANTS FOR user_name;
-- 5. Check user settings: SELECT * FROM system.users WHERE name = 'user_name';
-- 6. Restart ClickHouse if needed: docker restart clickhouse_prod

-- If permissions are not working:
-- 1. Check grants: SHOW GRANTS FOR user_name;
-- 2. Check roles: SHOW GRANTS FOR ROLE role_name;
-- 3. Verify database/table exists
-- 4. Check if user has correct profile settings

-- ==============================================
-- EXAMPLE: COMPLETE USER SETUP WORKFLOW
-- ==============================================
-- 
-- 1. Connect as default user:
   clickhouse-client -h localhost -u default --password
--
-- 2. Create roles:
   CREATE ROLE data_analyst;
   CREATE ROLE data_engineer;
--
-- 3. Create users:
   CREATE USER analyst1 IDENTIFIED BY 'AnalystPass123!';
   CREATE USER engineer1 IDENTIFIED BY 'EngineerPass456!';
--
-- 4. Grant permissions to roles:
   GRANT SELECT ON *.* TO data_analyst;
   GRANT ALL ON analytics.* TO data_engineer;
--
-- 5. Assign roles to users:
   GRANT data_analyst TO analyst1;
   GRANT data_engineer TO engineer1;
--
-- 6. Set quotas:
   CREATE QUOTA analyst_quota FOR INTERVAL 1 HOUR MAX QUERIES 100 TO analyst1;
--
-- 7. Test access:
   clickhouse-client -h localhost -u analyst1 --password
   clickhouse-client -h localhost -u engineer1 --password
