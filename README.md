# ClickHouse Production Docker Setup

This repository provides a **production-ready ClickHouse setup** using Docker Compose with multiple user configurations for different access levels.

## 📚 Documentation

- **[📖 Complete Help Guide](help.md)** - Comprehensive ClickHouse reference with detailed explanations, examples, and best practices
- **[⚡ Quick Cheat Sheet](cheat-sheet.md)** - Essential commands and patterns for daily ClickHouse operations
- **[👥 User Management Script](user-management.sql)** - Complete user management toolkit with roles, permissions, quotas, and security best practices

## 🚀 Features
- Exposes ClickHouse on **TCP (9000)** and **HTTP (8123)** ports
- Multi-user authentication with different privilege levels
- Data persistence using Docker volumes
- Custom configs for `config.xml` and `users.xml`
- Read-only profiles for analytics tools

## 👥 User Configuration Summary

### **Super User (`default`)**
- **Password**: `hello`
- **Privileges**: Full system access with access management

### **Data Processor (`data-processor`)**
- **Password**: `data123`
- **Privileges**: Read/Write access for application services

### **Metabase (`metabase`)**
- **Password**: `meta456`
- **Privileges**: Read-only access

### **Power BI (`power-bi`)**
- **Password**: `power789`
- **Privileges**: Read-only access

## 🌐 Access Information
- **HTTP Interface**: `http://172.30.63.35:8123`
- **Native Protocol**: `172.30.63.35:9000`
- **Container Name**: `clickhouse_prod`

## 🔧 Configuration Files
- **Config**: `/home/e.soltani/click-house-setup/config/config.xml`
- **Users**: `/home/e.soltani/click-house-setup/config/users.xml`
- **Data**: `/home/e.soltani/click-house-setup/data/`
- **Logs**: `/home/e.soltani/click-house-setup/logs/`

## 📦 Setup Instructions

### 1. Start ClickHouse
```bash
docker compose up -d
```

### 2. Check Logs
```bash
docker compose logs -f clickhouse
```

### 3. Test Connections

#### HTTP Interface
```bash
# Test with default user
curl "http://172.30.63.35:8123/?query=SELECT+version()" -u default:hello

# Test with data-processor user
curl "http://172.30.63.35:8123/?query=SELECT+version()" -u data-processor:data123

# Test with read-only users
curl "http://172.30.63.35:8123/?query=SELECT+version()" -u metabase:meta456
curl "http://172.30.63.35:8123/?query=SELECT+version()" -u power-bi:power789
```

#### TCP Client
```bash
# Connect with default user
clickhouse-client -h 172.30.63.35 -u default --password --port 9000

# Connect with data-processor user
clickhouse-client -h 172.30.63.35 -u data-processor --password --port 9000
```

#### Docker Exec
```bash
# Connect via container
docker exec -it clickhouse_prod clickhouse-client -u default --password
```

## 🛠 Testing

1. Run the container with `docker compose up -d`
2. Test HTTP connections:
   ```bash
   curl "http://172.30.63.35:8123/?query=SELECT+1" -u default:hello
   ```
   Expected output:
   ```
   1
   ```

3. Test user privileges:
   ```bash
   # Super user can show users
   curl "http://172.30.63.35:8123/?query=SHOW+USERS" -u default:hello
   
   # Read-only users cannot show users
   curl "http://172.30.63.35:8123/?query=SHOW+USERS" -u metabase:meta456
   ```

4. Connect via TCP:
   ```bash
   docker exec -it clickhouse_prod clickhouse-client -u default --password
   ```
   Run:
   ```sql
   SELECT version();
   SHOW USERS;
   ```

## 🔐 Security Notes
- All users have network access from any IP (`::/0`)
- Super user has `access_management=1` for full privileges
- Read-only users are restricted to `readonly=1` profile
- All passwords are SHA256 hashed in the configuration