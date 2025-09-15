# ClickHouse Cheat Sheet

## 🚀 Quick Start

### Connection
**HTTP Interface** - RESTful API for web applications and simple queries
```bash
curl "http://localhost:8123/?query=SELECT+version()" -u default:hello
```

**TCP Client** - Native protocol for high-performance applications
```bash
clickhouse-client -h localhost -u default --password --port 9000
```

**Docker** - Direct access to containerized ClickHouse instance
```bash
docker exec -it clickhouse_prod clickhouse-client -u default --password
```

### Basic Commands
**System Information** - Essential commands to explore your ClickHouse instance
```sql
-- Show version - Display ClickHouse version and build info
SELECT version();

-- Show databases - List all available databases
SHOW DATABASES;

-- Show tables - List tables in current database
SHOW TABLES;

-- Show users - Display all configured users
SHOW USERS;

-- Show processes - View currently running queries
SHOW PROCESSLIST;
```

## 📊 Table Engines

### **Analytical Engines**

#### **MergeTree** (Base Engine)
**Purpose**: The foundation engine for analytical workloads with partitioning, indexing, and TTL support. Best for time-series data, logs, and large datasets requiring fast analytical queries.

```sql
CREATE TABLE events (
    timestamp DateTime,
    user_id UInt64,
    event_type String,
    properties Map(String, String)
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(timestamp)
ORDER BY (user_id, timestamp)
TTL timestamp + INTERVAL 1 YEAR;
```

#### **ReplacingMergeTree** (Deduplication)
**Purpose**: Automatically removes duplicate rows based on primary key during merges. Ideal for user profiles, configurations, or any data where the latest version should replace older ones.

```sql
CREATE TABLE user_profiles (
    user_id UInt64,
    name String,
    email String,
    updated_at DateTime
) ENGINE = ReplacingMergeTree(updated_at)
ORDER BY user_id;
```

#### **SummingMergeTree** (Aggregation)
**Purpose**: Automatically sums numeric columns during merges. Perfect for counters, metrics, and aggregated statistics where you want to pre-compute sums.

```sql
CREATE TABLE daily_stats (
    date Date,
    user_id UInt64,
    page_views UInt64,
    clicks UInt64
) ENGINE = SummingMergeTree()
PARTITION BY toYYYYMM(date)
ORDER BY (date, user_id);
```

#### **AggregatingMergeTree** (Pre-aggregation)
**Purpose**: Stores pre-computed aggregate states for complex aggregations. Excellent for OLAP cubes and real-time analytics where you need fast aggregation queries.

```sql
CREATE TABLE metrics (
    timestamp DateTime,
    metric_name String,
    value Float64
) ENGINE = AggregatingMergeTree()
PARTITION BY toYYYYMM(timestamp)
ORDER BY (metric_name, timestamp)
SETTINGS index_granularity = 8192;
```

#### **CollapsingMergeTree** (Event Sourcing)
**Purpose**: Handles event sourcing patterns by collapsing rows with +1 and -1 signs. Used for tracking changes, state transitions, and maintaining running totals.

```sql
CREATE TABLE user_events (
    user_id UInt64,
    event_type String,
    sign Int8,
    timestamp DateTime
) ENGINE = CollapsingMergeTree(sign)
ORDER BY (user_id, timestamp);
```

### **Distributed Engines**

#### **ReplicatedMergeTree** (High Availability)
**Purpose**: Provides data replication across multiple servers for high availability and fault tolerance. Essential for production environments requiring data redundancy.

```sql
CREATE TABLE replicated_events (
    timestamp DateTime,
    user_id UInt64,
    event_type String
) ENGINE = ReplicatedMergeTree('/clickhouse/tables/events', 'replica1')
PARTITION BY toYYYYMM(timestamp)
ORDER BY (user_id, timestamp);
```

#### **Distributed** (Sharding)
**Purpose**: Virtual table that distributes queries across multiple shards and replicas. Enables horizontal scaling and load distribution across cluster nodes.

```sql
CREATE TABLE distributed_events AS events
ENGINE = Distributed(cluster_name, database, events, rand());
```

### **Simple Engines**

#### **Memory** (In-Memory)
**Purpose**: Stores data in RAM for ultra-fast access. Perfect for temporary data, caching, or small datasets that need maximum performance.

```sql
CREATE TABLE temp_data (
    id UInt64,
    value String
) ENGINE = Memory;
```

#### **TinyLog** (Testing)
**Purpose**: Extremely simple engine for testing and development. No indexing or compression, suitable for small datasets and prototyping.

```sql
CREATE TABLE test_data (
    id UInt64,
    name String
) ENGINE = TinyLog;
```

### **External Engines**

#### **File** (External Files)
**Purpose**: Reads data directly from files (CSV, JSON, Parquet, etc.) without importing. Useful for one-time analysis or when data changes frequently.

```sql
CREATE TABLE file_data (
    id UInt64,
    name String
) ENGINE = File(CSV, 'data.csv');
```

#### **URL** (HTTP Data)
**Purpose**: Fetches data from HTTP/HTTPS endpoints in real-time. Ideal for consuming REST APIs or web services directly in queries.

```sql
CREATE TABLE url_data (
    id UInt64,
    name String
) ENGINE = URL('https://api.example.com/data', CSV);
```

#### **Kafka** (Streaming)
**Purpose**: Consumes real-time data streams from Apache Kafka. Perfect for event streaming, real-time analytics, and data pipeline ingestion.

```sql
CREATE TABLE kafka_events (
    timestamp DateTime,
    user_id UInt64,
    event_type String
) ENGINE = Kafka()
SETTINGS kafka_broker_list = 'localhost:9092',
         kafka_topic_list = 'events',
         kafka_group_name = 'clickhouse_consumer',
         kafka_format = 'JSONEachRow';
```

### **Special Engines**

#### **MaterializedView** (Real-time Aggregation)
**Purpose**: Automatically maintains pre-computed query results that update in real-time. Excellent for dashboards, real-time metrics, and complex aggregations.

```sql
CREATE MATERIALIZED VIEW daily_summary
ENGINE = SummingMergeTree()
PARTITION BY toYYYYMM(date)
ORDER BY (date, user_id)
AS SELECT
    toDate(timestamp) as date,
    user_id,
    count() as events_count
FROM events
GROUP BY date, user_id;
```

#### **Dictionary** (Lookup Tables)
**Purpose**: Provides fast key-value lookups with minimal memory usage. Perfect for reference data, mappings, and frequently accessed lookup tables.

```sql
CREATE DICTIONARY user_names (
    user_id UInt64,
    name String
) PRIMARY KEY user_id
SOURCE(CLICKHOUSE(TABLE 'users' DB 'default'))
LAYOUT(HASHED());
```

## 🔧 Data Types

### **Numeric Types**
**Purpose**: Store numeric values with different precision and range requirements
```sql
-- Integers - Whole numbers with various bit sizes
UInt8, UInt16, UInt32, UInt64  -- Unsigned integers (0 to 2^n-1)
Int8, Int16, Int32, Int64      -- Signed integers (-2^(n-1) to 2^(n-1)-1)

-- Floats - Decimal numbers with floating point precision
Float32, Float64               -- 32-bit and 64-bit floating point numbers

-- Decimal - Fixed-point decimal numbers for financial calculations
Decimal32(4), Decimal64(8), Decimal128(16)  -- Precision and scale control
```

### **String Types**
**Purpose**: Store text data with different storage characteristics
```sql
-- Strings - Variable-length text storage
String, FixedString(10)        -- Variable vs fixed-length strings

-- UUID - Universally unique identifiers
UUID                           -- 128-bit unique identifiers
```

### **Date/Time Types**
**Purpose**: Handle temporal data with various precision levels
```sql
-- Dates - Calendar dates without time
Date, Date32                   -- Date only (1970-2106 vs 1900-2299)

-- DateTimes - Timestamps with time information
DateTime, DateTime64(3)        -- Seconds vs microseconds precision

-- Intervals - Time duration calculations
INTERVAL 1 DAY, INTERVAL 1 HOUR  -- Time arithmetic operations
```

### **Complex Types**
**Purpose**: Store structured data and collections
```sql
-- Arrays - Ordered collections of same-type elements
Array(String), Array(UInt64)   -- Lists of values

-- Maps - Key-value pairs for structured data
Map(String, String), Map(String, UInt64)  -- Dictionary-like structures

-- Tuples - Fixed-size ordered collections of different types
Tuple(String, UInt64, Float64)  -- Structured records

-- Nested - Arrays of structures for complex hierarchical data
Nested(name String, value UInt64)  -- Array of objects
```

## 📈 Common Queries

### **Aggregations**
**Purpose**: Perform statistical calculations and data summarization across groups
```sql
-- Basic aggregations - Count, sum, average, and statistical functions
SELECT 
    count(),                                    -- Total row count
    countIf(event_type = 'click'),             -- Conditional counting
    uniq(user_id),                             -- Count unique values
    sum(page_views),                           -- Sum numeric values
    avg(duration),                             -- Calculate average
    quantile(0.95)(response_time)              -- 95th percentile
FROM events;

-- Window functions - Row-level calculations with partitioning and ordering
SELECT 
    user_id,
    event_type,
    row_number() OVER (PARTITION BY user_id ORDER BY timestamp),  -- Sequential numbering
    lag(event_type) OVER (PARTITION BY user_id ORDER BY timestamp) -- Previous row value
FROM events;
```

### **Time Series Queries**
**Purpose**: Analyze data over time with grouping and trend calculations
```sql
-- Group by time intervals - Aggregate data into time buckets
SELECT 
    toStartOfHour(timestamp) as hour,
    count() as events
FROM events
WHERE timestamp >= now() - INTERVAL 24 HOUR
GROUP BY hour
ORDER BY hour;

-- Moving averages - Calculate rolling averages for trend analysis
SELECT 
    timestamp,
    value,
    avg(value) OVER (ORDER BY timestamp ROWS BETWEEN 9 PRECEDING AND CURRENT ROW) as moving_avg
FROM metrics;
```

### **Array Operations**
**Purpose**: Work with array data types for complex data manipulation
```sql
-- Array functions - Explode arrays and perform array-level operations
SELECT 
    arrayJoin(tags) as tag,                    -- Flatten array into rows
    count()
FROM events
GROUP BY tag;

-- Array filtering - Filter array elements based on conditions
SELECT 
    user_id,
    arrayFilter(x -> x > 100, values) as filtered_values  -- Keep only values > 100
FROM user_metrics;
```

## 🎯 Performance Tips

### **Indexing**
**Purpose**: Optimize query performance by creating efficient data access paths
```sql
-- Primary key (always sorted) - Defines the sort order for optimal range queries
ORDER BY (user_id, timestamp)

-- Secondary indexes - Create additional indexes for specific column patterns
ALTER TABLE events ADD INDEX idx_event_type event_type TYPE set(0) GRANULARITY 1;

-- Bloom filter indexes - Fast existence checks for large datasets
ALTER TABLE events ADD INDEX idx_user_id user_id TYPE bloom_filter GRANULARITY 1;
```

### **Partitioning**
**Purpose**: Organize data into logical groups for faster queries and maintenance
```sql
-- Time-based partitioning - Group data by time periods for efficient time-range queries
PARTITION BY toYYYYMM(timestamp)

-- Hash partitioning - Distribute data evenly across partitions using hash functions
PARTITION BY intHash64(user_id) % 10

-- List partitioning - Group data by categorical values
PARTITION BY event_type
```

### **Compression**
**Purpose**: Reduce storage space and improve I/O performance through data compression
```sql
-- Column compression - Apply specific compression algorithms to columns
ALTER TABLE events MODIFY COLUMN properties CODEC(ZSTD(3));

-- Table compression - Configure table-level compression settings
CREATE TABLE compressed_events AS events
ENGINE = MergeTree()
ORDER BY (user_id, timestamp)
SETTINGS index_granularity = 8192;
```

## 🔄 Data Manipulation

### **Inserting Data**
**Purpose**: Add new data to tables with various insertion methods
```sql
-- Single insert - Add one row at a time
INSERT INTO events VALUES (now(), 123, 'click', {'page': '/home'});

-- Batch insert - Insert multiple rows efficiently in one operation
INSERT INTO events VALUES 
    (now(), 123, 'click', {'page': '/home'}),
    (now(), 124, 'view', {'page': '/about'});

-- From file - Import data directly from external files
INSERT INTO events FROM INFILE 'data.csv' FORMAT CSV;
```

### **Updating Data**
**Purpose**: Modify existing data using different strategies based on table engine
```sql
-- Using ReplacingMergeTree - Insert new version to replace old one
INSERT INTO user_profiles VALUES (123, 'John', 'john@example.com', now());

-- Using ALTER (expensive) - Direct row updates (use sparingly)
ALTER TABLE events UPDATE event_type = 'new_type' WHERE user_id = 123;
```

### **Deleting Data**
**Purpose**: Remove data efficiently using partition drops or TTL policies
```sql
-- Drop partition - Remove entire partitions (fastest method)
ALTER TABLE events DROP PARTITION '202401';

-- Delete rows (expensive) - Remove specific rows (use sparingly)
ALTER TABLE events DELETE WHERE user_id = 123;

-- Using TTL - Automatic data expiration based on time rules
ALTER TABLE events MODIFY TTL timestamp + INTERVAL 1 YEAR;
```

## 🌐 Distributed Queries

### **Cluster Setup**
**Purpose**: Configure multiple ClickHouse servers for horizontal scaling and high availability
```xml
<!-- config.xml -->
<clickhouse_remote_servers>
    <cluster_name>
        <shard>
            <replica>
                <host>server1</host>
                <port>9000</port>
            </replica>
        </shard>
        <shard>
            <replica>
                <host>server2</host>
                <port>9000</port>
            </replica>
        </shard>
    </cluster_name>
</clickhouse_remote_servers>
```

### **Distributed Queries**
**Purpose**: Execute queries across multiple servers in a cluster for parallel processing
```sql
-- Query across cluster - Run queries on all servers in the cluster
SELECT count() FROM cluster('cluster_name', 'database.events');

-- Insert to cluster - Distribute data across cluster nodes
INSERT INTO cluster('cluster_name', 'database.events') VALUES (...);
```

## 🔍 Monitoring & Debugging

### **System Tables**
**Purpose**: Access internal ClickHouse information for monitoring, debugging, and performance analysis
```sql
-- Query logs - View all executed queries and their performance metrics
SELECT * FROM system.query_log WHERE event_date = today();

-- Table sizes - Monitor disk usage and table growth
SELECT 
    database,
    table,
    formatReadableSize(sum(bytes)) as size
FROM system.parts
GROUP BY database, table
ORDER BY sum(bytes) DESC;

-- Memory usage - Check current memory consumption
SELECT * FROM system.memory_usage;

-- Processes - View currently running queries and their status
SELECT * FROM system.processes;
```

### **Performance Analysis**
**Purpose**: Analyze query performance and identify optimization opportunities
```sql
-- Query profiling - Enable detailed query logging and progress tracking
SET send_progress_in_http_headers = 1;
SET log_queries = 1;

-- Explain query - Show query execution plan and optimization details
EXPLAIN PLAN SELECT * FROM events WHERE user_id = 123;

-- Query statistics - Find slow queries and performance bottlenecks
SELECT 
    query,
    query_duration_ms,
    read_rows,
    read_bytes
FROM system.query_log
WHERE event_date = today()
ORDER BY query_duration_ms DESC
LIMIT 10;
```

## 🛠 Maintenance

### **Table Maintenance**
**Purpose**: Keep tables optimized and healthy for optimal performance
```sql
-- Optimize table - Merge data parts and optimize storage layout
OPTIMIZE TABLE events FINAL;

-- Check table health - Verify table integrity and detect issues
CHECK TABLE events;

-- Repair table - Fix corrupted tables and restore data integrity
REPAIR TABLE events;
```

### **Backup & Restore**
**Purpose**: Create data backups and restore from them when needed
```sql
-- Create backup - Duplicate table structure and data for backup purposes
CREATE TABLE events_backup AS events;

-- Restore from backup - Restore data from backup table
INSERT INTO events SELECT * FROM events_backup;
```

## 📚 Useful Functions

### **Date Functions**
**Purpose**: Manipulate and format date/time values for time-based analysis
```sql
-- Time functions - Get current time and basic date operations
now(), today(), yesterday()
toStartOfHour(), toStartOfDay(), toStartOfMonth()
formatDateTime(timestamp, '%Y-%m-%d %H:%M:%S')
```

### **String Functions**
**Purpose**: Process and manipulate text data with various string operations
```sql
-- String operations - Basic text manipulation and formatting
length(), upper(), lower(), trim()
splitByChar(',', 'a,b,c')
match('hello', '.*ll.*')
```

### **Array Functions**
**Purpose**: Work with array data types for complex data processing
```sql
-- Array operations - Manipulate arrays and perform array-level calculations
arrayJoin(), arrayFilter(), arrayMap()
has(array, element), indexOf(array, element)
groupArray(), groupUniqArray()
```

### **JSON Functions**
**Purpose**: Parse and extract data from JSON strings and objects
```sql
-- JSON operations - Extract values and check existence in JSON data
JSONExtractString(json, 'key')
JSONExtractUInt(json, 'key')
JSONHas(json, 'key')
```

---

## 🎯 Quick Reference

**Purpose**: Essential commands and settings for daily ClickHouse operations

| Operation | Command | Description |
|-----------|---------|-------------|
| Connect | `clickhouse-client -h localhost` | Connect to ClickHouse server |
| Show tables | `SHOW TABLES` | List all tables in current database |
| Describe table | `DESCRIBE table_name` | Show table structure and column details |
| Show databases | `SHOW DATABASES` | List all available databases |
| Kill query | `KILL QUERY WHERE query_id = '...'` | Terminate a running query |
| Show settings | `SHOW SETTINGS` | Display current configuration settings |
| Show functions | `SHOW FUNCTIONS` | List all available functions |

**Default Ports:**
- HTTP: 8123 - Web interface and REST API
- Native: 9000 - High-performance TCP protocol
- Inter-server: 9009 - Server-to-server communication

**Key Settings:**
- `max_memory_usage`: 10000000000 (10GB) - Maximum memory per query
- `max_execution_time`: 300 (5 minutes) - Query timeout limit
- `max_threads`: 4 - Maximum parallel threads for query execution
