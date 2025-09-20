# New Relic Query Language (NRQL) - Troubleshooting Queries

This document contains useful NRQL queries for troubleshooting the New Relic PM Exercise application.

## Application Performance Queries

### Response Time Analysis
```nrql
-- Overall response time trend
SELECT percentile(duration, 50, 95, 99) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
TIMESERIES

-- Response time by endpoint
SELECT percentile(duration, 95) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
FACET request.uri 
ORDER BY percentile(duration, 95) DESC

-- Slowest transactions
SELECT name, percentile(duration, 95), count(*) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
AND duration > 1000 
FACET name 
ORDER BY percentile(duration, 95) DESC 
LIMIT 10
```

### Throughput Analysis
```nrql
-- Requests per minute
SELECT rate(count(*), 1 minute) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
TIMESERIES

-- Throughput by endpoint
SELECT rate(count(*), 1 minute) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
FACET request.uri 
TIMESERIES

-- Peak traffic times
SELECT count(*) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
FACET hourOf(timestamp) 
ORDER BY count(*) DESC
```

### Error Rate Analysis
```nrql
-- Overall error rate
SELECT percentage(count(*), WHERE error IS true) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
TIMESERIES

-- Error rate by endpoint
SELECT percentage(count(*), WHERE error IS true) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
FACET request.uri 
ORDER BY percentage(count(*), WHERE error IS true) DESC

-- Error details
SELECT name, count(*) 
FROM TransactionError 
WHERE appName = 'NR-PM-Exercise' 
FACET error.class 
ORDER BY count(*) DESC 
LIMIT 10
```

## Infrastructure Queries

### EC2 Instance Health
```nrql
-- CPU utilization
SELECT average(cpuPercent) 
FROM SystemSample 
WHERE hostname LIKE '%nr-pm-ec2%' 
TIMESERIES

-- Memory utilization
SELECT average(memoryUsedPercent) 
FROM SystemSample 
WHERE hostname LIKE '%nr-pm-ec2%' 
TIMESERIES

-- Load average
SELECT average(loadAverageOneMinute) 
FROM SystemSample 
WHERE hostname LIKE '%nr-pm-ec2%' 
TIMESERIES

-- Disk usage
SELECT average(diskUsedPercent) 
FROM StorageSample 
WHERE hostname LIKE '%nr-pm-ec2%' 
TIMESERIES
```

### Network Performance
```nrql
-- Network I/O
SELECT average(receiveBytesPerSecond), average(transmitBytesPerSecond) 
FROM NetworkSample 
WHERE hostname LIKE '%nr-pm-ec2%' 
TIMESERIES

-- Network errors
SELECT sum(receiveErrorsPerSecond), sum(transmitErrorsPerSecond) 
FROM NetworkSample 
WHERE hostname LIKE '%nr-pm-ec2%' 
TIMESERIES
```

## Database Queries

### PostgreSQL Performance
```nrql
-- Database connections
SELECT average(numbackends) 
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
TIMESERIES

-- Query performance
SELECT average(meanTime) 
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
AND metricName = 'pg_stat_database' 
TIMESERIES

-- Active queries
SELECT count(*) 
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
AND metricName = 'pg_stat_activity' 
AND state = 'active' 
TIMESERIES

-- Database size
SELECT average(database_size_bytes) 
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
AND metricName = 'custom.database_size' 
TIMESERIES
```

### RDS Metrics
```nrql
-- RDS CPU utilization
SELECT average(CPUUtilization) 
FROM AwsRdsSample 
WHERE dbInstanceIdentifier LIKE '%nr-pm-postgres%' 
TIMESERIES

-- RDS connections
SELECT average(DatabaseConnections) 
FROM AwsRdsSample 
WHERE dbInstanceIdentifier LIKE '%nr-pm-postgres%' 
TIMESERIES

-- RDS free storage
SELECT average(FreeStorageSpace) 
FROM AwsRdsSample 
WHERE dbInstanceIdentifier LIKE '%nr-pm-postgres%' 
TIMESERIES

-- RDS read/write IOPS
SELECT average(ReadIOPS), average(WriteIOPS) 
FROM AwsRdsSample 
WHERE dbInstanceIdentifier LIKE '%nr-pm-postgres%' 
TIMESERIES
```

## AWS Services Queries

### Application Load Balancer
```nrql
-- ALB request count
SELECT sum(RequestCount) 
FROM AwsApplicationElbSample 
WHERE loadBalancerName LIKE '%nr-pm-alb%' 
TIMESERIES

-- ALB response time
SELECT average(TargetResponseTime) 
FROM AwsApplicationElbSample 
WHERE loadBalancerName LIKE '%nr-pm-alb%' 
TIMESERIES

-- ALB target health
SELECT average(HealthyHostCount), average(UnHealthyHostCount) 
FROM AwsApplicationElbSample 
WHERE loadBalancerName LIKE '%nr-pm-alb%' 
TIMESERIES

-- ALB error rates
SELECT sum(HTTPCode_Target_4XX_Count), sum(HTTPCode_Target_5XX_Count) 
FROM AwsApplicationElbSample 
WHERE loadBalancerName LIKE '%nr-pm-alb%' 
TIMESERIES
```

### VPC and Network
```nrql
-- VPC flow logs (inbound)
SELECT sum(bytes) 
FROM AwsVpcFlowLogSample 
WHERE vpcId = 'vpc-xxxxxxxx' 
AND action = 'ACCEPT' 
AND direction = 'ingress' 
TIMESERIES

-- VPC flow logs (outbound)
SELECT sum(bytes) 
FROM AwsVpcFlowLogSample 
WHERE vpcId = 'vpc-xxxxxxxx' 
AND action = 'ACCEPT' 
AND direction = 'egress' 
TIMESERIES

-- Subnet utilization
SELECT average(ipAddressCount) 
FROM AwsVpcSample 
WHERE vpcId = 'vpc-xxxxxxxx' 
TIMESERIES
```

## Custom Business Metrics

### User Activity
```nrql
-- User count over time
SELECT average(user_count) 
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
AND metricName = 'custom.user_count' 
TIMESERIES

-- Recent user registrations
SELECT average(recent_users) 
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
AND metricName = 'custom.recent_users' 
TIMESERIES

-- User count by email domain
SELECT average(user_count) 
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
AND metricName = 'custom.user_count_by_domain' 
FACET email_domain 
TIMESERIES
```

### Application Health
```nrql
-- Health check status
SELECT count(*) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
AND request.uri = '/actuator/health' 
TIMESERIES

-- Cache hit rate
SELECT percentage(count(*), WHERE cache.hit IS true) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
TIMESERIES

-- Database query performance
SELECT average(databaseCallDuration) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
TIMESERIES
```

## Alerting Queries

### High Response Time Alert
```nrql
SELECT percentile(duration, 95) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
AND duration > 2000
```

### High Error Rate Alert
```nrql
SELECT percentage(count(*), WHERE error IS true) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
AND error IS true
```

### High CPU Usage Alert
```nrql
SELECT average(cpuPercent) 
FROM SystemSample 
WHERE hostname LIKE '%nr-pm-ec2%' 
AND cpuPercent > 80
```

### Database Connection Alert
```nrql
SELECT average(numbackends) 
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
AND numbackends > 80
```

## Troubleshooting Queries

### Find Slow Database Queries
```nrql
SELECT query, average(meanTime), count(*) 
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
AND metricName = 'pg_stat_statements' 
AND meanTime > 1000 
FACET query 
ORDER BY average(meanTime) DESC 
LIMIT 10
```

### Identify Memory Leaks
```nrql
SELECT average(memoryUsedPercent) 
FROM SystemSample 
WHERE hostname LIKE '%nr-pm-ec2%' 
TIMESERIES
```

### Check for Network Bottlenecks
```nrql
SELECT average(receiveBytesPerSecond), average(transmitBytesPerSecond) 
FROM NetworkSample 
WHERE hostname LIKE '%nr-pm-ec2%' 
TIMESERIES
```

### Monitor Cache Performance
```nrql
SELECT average(cache.hit), average(cache.miss) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
TIMESERIES
```

## Dashboard Queries

### Overview Dashboard
```nrql
-- Application health score
SELECT average(apm.service.health) 
FROM NrpmexerciseApplicationSample 
WHERE appName = 'NR-PM-Exercise' 
TIMESERIES

-- Key performance indicators
SELECT 
  percentile(duration, 95) as 'Response Time (95th)',
  rate(count(*), 1 minute) as 'Throughput (RPM)',
  percentage(count(*), WHERE error IS true) as 'Error Rate %'
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
TIMESERIES
```

### Infrastructure Dashboard
```nrql
-- System resource utilization
SELECT 
  average(cpuPercent) as 'CPU %',
  average(memoryUsedPercent) as 'Memory %',
  average(diskUsedPercent) as 'Disk %'
FROM SystemSample 
WHERE hostname LIKE '%nr-pm-ec2%' 
TIMESERIES
```

### Database Dashboard
```nrql
-- Database performance metrics
SELECT 
  average(numbackends) as 'Connections',
  average(meanTime) as 'Query Time (ms)',
  average(database_size_bytes) as 'DB Size (bytes)'
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
TIMESERIES
```
