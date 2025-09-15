# ClickHouse Cheat Sheet

## 🚀 Quick Connection

| Method | Command | Example |
|--------|---------|---------|
| HTTP | `curl "http://localhost:8123/?query=SELECT+1" -u user:pass` | `curl "http://localhost:8123/?query=SELECT+version()" -u default:hello` |
| TCP | `clickhouse-client -h localhost -u user --password` | `clickhouse-client -h localhost -u default --password` |
| Docker | `docker exec -it container clickhouse-client` | `docker exec -it clickhouse_prod clickhouse-client` |

## 📊 Essential Table Engines

| Engine | Use Case | Example |
|--------|----------|---------|
| **MergeTree** | Main analytical engine | `ENGINE = MergeTree() ORDER BY (user_id, timestamp)` |
| **ReplacingMergeTree** | Deduplication | `ENGINE = ReplacingMergeTree(updated_at) ORDER BY user_id` |
| **SummingMergeTree** | Counters/Aggregation | `ENGINE = SummingMergeTree() ORDER BY (date, user_id)` |
| **Memory** | Temporary data | `ENGINE = Memory` |
| **MaterializedView** | Real-time aggregation | `CREATE MATERIALIZED VIEW mv AS SELECT ...` |

## 🏗️ Common Table Patterns

| Pattern | SQL Example |
|---------|-------------|
| **Time Series** | `CREATE TABLE events (timestamp DateTime, user_id UInt64, event String) ENGINE = MergeTree() PARTITION BY toYYYYMM(timestamp) ORDER BY (user_id, timestamp)` |
| **User Profiles** | `CREATE TABLE users (id UInt64, name String, email String, updated_at DateTime) ENGINE = ReplacingMergeTree(updated_at) ORDER BY id` |
| **Daily Stats** | `CREATE TABLE daily_stats (date Date, user_id UInt64, views UInt64) ENGINE = SummingMergeTree() PARTITION BY toYYYYMM(date) ORDER BY (date, user_id)` |
| **Logs** | `CREATE TABLE logs (timestamp DateTime, level String, message String) ENGINE = MergeTree() PARTITION BY toDate(timestamp) ORDER BY timestamp` |

## 🔢 Essential Data Types

| Category | Types | Example |
|----------|-------|---------|
| **Integers** | `UInt8, UInt16, UInt32, UInt64, Int8, Int16, Int32, Int64` | `user_id UInt64` |
| **Floats** | `Float32, Float64` | `price Float64` |
| **Strings** | `String, FixedString(n)` | `name String, code FixedString(10)` |
| **Dates** | `Date, DateTime, DateTime64` | `created_at DateTime, birth_date Date` |
| **Arrays** | `Array(Type)` | `tags Array(String), scores Array(UInt32)` |
| **Maps** | `Map(KeyType, ValueType)` | `properties Map(String, String)` |

## 📈 Most Used Queries

| Query Type | SQL Example |
|------------|-------------|
| **Basic Select** | `SELECT user_id, count() FROM events GROUP BY user_id` |
| **Time Filtering** | `SELECT * FROM events WHERE timestamp >= now() - INTERVAL 1 DAY` |
| **Top N** | `SELECT user_id, count() as events FROM events GROUP BY user_id ORDER BY events DESC LIMIT 10` |
| **Time Grouping** | `SELECT toStartOfHour(timestamp) as hour, count() FROM events GROUP BY hour` |
| **Conditional Count** | `SELECT countIf(event_type = 'click') as clicks, countIf(event_type = 'view') as views FROM events` |
| **Unique Users** | `SELECT uniq(user_id) as unique_users FROM events` |
| **Array Operations** | `SELECT arrayJoin(tags) as tag, count() FROM events GROUP BY tag` |

## 🎯 Common Aggregations

| Function | Purpose | Example |
|----------|---------|---------|
| `count()` | Count rows | `SELECT count() FROM events` |
| `countIf(condition)` | Conditional count | `SELECT countIf(price > 100) FROM products` |
| `uniq(column)` | Count unique values | `SELECT uniq(user_id) FROM events` |
| `sum(column)` | Sum values | `SELECT sum(amount) FROM transactions` |
| `avg(column)` | Average | `SELECT avg(price) FROM products` |
| `min(column)` | Minimum | `SELECT min(timestamp) FROM events` |
| `max(column)` | Maximum | `SELECT max(timestamp) FROM events` |
| `quantile(0.95)(column)` | 95th percentile | `SELECT quantile(0.95)(response_time) FROM logs` |

## 📅 Date/Time Functions

| Function | Purpose | Example |
|----------|---------|---------|
| `now()` | Current timestamp | `SELECT now()` |
| `today()` | Today's date | `SELECT today()` |
| `yesterday()` | Yesterday's date | `SELECT yesterday()` |
| `toStartOfHour(dt)` | Start of hour | `SELECT toStartOfHour(timestamp) FROM events` |
| `toStartOfDay(dt)` | Start of day | `SELECT toStartOfDay(timestamp) FROM events` |
| `toStartOfMonth(dt)` | Start of month | `SELECT toStartOfMonth(timestamp) FROM events` |
| `formatDateTime(dt, format)` | Format date | `SELECT formatDateTime(now(), '%Y-%m-%d')` |

## 🔧 Data Manipulation

| Operation | SQL Example |
|-----------|-------------|
| **Insert Single** | `INSERT INTO events VALUES (now(), 123, 'click')` |
| **Insert Multiple** | `INSERT INTO events VALUES (now(), 123, 'click'), (now(), 124, 'view')` |
| **Insert from File** | `INSERT INTO events FROM INFILE 'data.csv' FORMAT CSV` |
| **Update** | `ALTER TABLE events UPDATE event_type = 'new_type' WHERE user_id = 123` |
| **Delete** | `ALTER TABLE events DELETE WHERE user_id = 123` |
| **Drop Partition** | `ALTER TABLE events DROP PARTITION '202401'` |

## 🏷️ Partitioning Strategies

| Strategy | SQL Example | Use Case |
|----------|-------------|----------|
| **By Month** | `PARTITION BY toYYYYMM(timestamp)` | Time series data |
| **By Day** | `PARTITION BY toDate(timestamp)` | High-frequency data |
| **By Hash** | `PARTITION BY intHash64(user_id) % 10` | User data |
| **By String** | `PARTITION BY event_type` | Categorical data |

## 🎛️ Essential Settings

| Setting | Default | Purpose |
|---------|---------|---------|
| `max_memory_usage` | 10000000000 | Max memory per query (10GB) |
| `max_execution_time` | 0 | Max query execution time |
| `max_threads` | 0 | Max threads for query |
| `index_granularity` | 8192 | Index granularity |
| `merge_tree_min_rows_for_concurrent_read` | 8192 | Concurrent read threshold |

## 🔍 System Queries

| Purpose | Query |
|---------|-------|
| **Show Tables** | `SHOW TABLES` |
| **Describe Table** | `DESCRIBE table_name` |
| **Show Databases** | `SHOW DATABASES` |
| **Table Sizes** | `SELECT database, table, formatReadableSize(sum(bytes)) as size FROM system.parts GROUP BY database, table` |
| **Running Queries** | `SELECT * FROM system.processes` |
| **Query History** | `SELECT query, query_duration_ms FROM system.query_log WHERE event_date = today() ORDER BY query_duration_ms DESC LIMIT 10` |

## 🚀 Performance Tips

| Tip | Example |
|-----|---------|
| **Use ORDER BY** | Always specify ORDER BY for MergeTree tables |
| **Partition Wisely** | Partition by time for time series data |
| **Use Appropriate Types** | Use UInt32 instead of UInt64 when possible |
| **Batch Inserts** | Insert multiple rows at once |
| **Use PREWHERE** | `SELECT * FROM events PREWHERE user_id = 123` |
| **Optimize Tables** | `OPTIMIZE TABLE events FINAL` |

## 📊 Common Patterns

| Pattern | SQL Example |
|---------|-------------|
| **Daily Active Users** | `SELECT toDate(timestamp) as date, uniq(user_id) as dau FROM events GROUP BY date` |
| **Conversion Funnel** | `SELECT countIf(event = 'view') as views, countIf(event = 'click') as clicks, countIf(event = 'purchase') as purchases FROM events` |
| **Rolling Average** | `SELECT date, avg(events) OVER (ORDER BY date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) as rolling_avg FROM daily_stats` |
| **Top Categories** | `SELECT category, count() as events FROM events GROUP BY category ORDER BY events DESC LIMIT 10` |
| **Hourly Distribution** | `SELECT toHour(timestamp) as hour, count() as events FROM events GROUP BY hour ORDER BY hour` |

## 🛠️ Maintenance Commands

| Command | Purpose |
|---------|---------|
| `OPTIMIZE TABLE table_name` | Optimize table |
| `CHECK TABLE table_name` | Check table health |
| `REPAIR TABLE table_name` | Repair table |
| `KILL QUERY WHERE query_id = '...'` | Kill specific query |
| `SHOW SETTINGS` | Show current settings |

## 📝 Quick Reference

| Need | Command |
|------|---------|
| **Connect** | `clickhouse-client -h localhost` |
| **Show help** | `clickhouse-client --help` |
| **Exit** | `EXIT` or `Ctrl+D` |
| **Clear screen** | `Ctrl+L` |
| **Cancel query** | `Ctrl+C` |

---

**Default Ports:** HTTP: 8123, Native: 9000  
**Key Files:** config.xml, users.xml  
**Data Directory:** /var/lib/clickhouse/  
**Logs:** /var/log/clickhouse-server/
