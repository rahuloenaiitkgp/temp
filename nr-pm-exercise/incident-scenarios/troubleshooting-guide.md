# New Relic PM Exercise - Troubleshooting Guide

This guide provides step-by-step instructions for troubleshooting high latency incidents using New Relic monitoring tools.

## Incident Scenarios

### Scenario 1: Network Bottleneck on ALB

**Symptoms:**
- High response times on ALB metrics
- Increased error rates
- Timeout errors from clients
- ALB target health issues

**Troubleshooting Steps:**

1. **Check ALB Metrics in New Relic:**
   ```nrql
   SELECT average(TargetResponseTime), sum(RequestCount), average(UnHealthyHostCount) 
   FROM AwsApplicationElbSample 
   WHERE loadBalancerName LIKE '%nr-pm-alb%' 
   TIMESERIES
   ```

2. **Analyze Response Time Trends:**
   - Look for sudden spikes in `TargetResponseTime`
   - Check if response times correlate with request volume
   - Identify if the issue is at ALB level or target level

3. **Check Target Health:**
   ```nrql
   SELECT average(HealthyHostCount), average(UnHealthyHostCount) 
   FROM AwsApplicationElbSample 
   WHERE loadBalancerName LIKE '%nr-pm-alb%' 
   TIMESERIES
   ```

4. **Investigate EC2 Instance Health:**
   ```nrql
   SELECT average(cpuPercent), average(memoryUsedPercent), average(loadAverageOneMinute) 
   FROM SystemSample 
   WHERE hostname LIKE '%nr-pm-ec2%' 
   TIMESERIES
   ```

5. **Check Application Performance:**
   ```nrql
   SELECT percentile(duration, 95), rate(count(*), 1 minute) 
   FROM Transaction 
   WHERE appName = 'NR-PM-Exercise' 
   TIMESERIES
   ```

**Root Cause Analysis:**
- If ALB response time is high but EC2 metrics are normal → ALB configuration issue
- If EC2 CPU/Memory is high → Application performance issue
- If both are high → Network connectivity issue

**Resolution Steps:**
1. Scale up ALB target group if targets are unhealthy
2. Adjust ALB health check settings
3. Review ALB security group rules
4. Check for network ACL issues
5. Consider ALB capacity scaling

### Scenario 2: Inaccurate ALB Configuration Affecting Network Connectivity

**Symptoms:**
- Complete service unavailability
- 502/503 errors from ALB
- No traffic reaching application
- ALB target group shows all targets unhealthy

**Troubleshooting Steps:**

1. **Check ALB Target Group Health:**
   ```nrql
   SELECT average(HealthyHostCount), average(UnHealthyHostCount) 
   FROM AwsApplicationElbSample 
   WHERE loadBalancerName LIKE '%nr-pm-alb%' 
   TIMESERIES
   ```

2. **Verify ALB Listener Configuration:**
   - Check if listener is properly configured
   - Verify target group routing rules
   - Check SSL/TLS configuration if applicable

3. **Check Security Group Rules:**
   ```nrql
   SELECT * FROM AwsVpcSample 
   WHERE vpcId = 'vpc-xxxxxxxx' 
   AND metricName = 'security_group_rules'
   ```

4. **Verify Network ACLs:**
   - Check if network ACLs are blocking traffic
   - Verify subnet routing tables
   - Check internet gateway configuration

5. **Test Application Direct Access:**
   ```nrql
   SELECT count(*) FROM Transaction 
   WHERE appName = 'NR-PM-Exercise' 
   AND request.uri = '/actuator/health'
   TIMESERIES
   ```

**Common Configuration Issues:**
- Incorrect target group port configuration
- Security group rules blocking ALB traffic
- Network ACL blocking outbound traffic
- Incorrect health check path
- Target group protocol mismatch

**Resolution Steps:**
1. Fix target group port configuration
2. Update security group rules
3. Correct network ACL settings
4. Fix health check configuration
5. Verify listener rules

## General Troubleshooting Methodology

### 1. Start with High-Level Metrics
- Check overall application health
- Review error rates and response times
- Identify the scope of the issue

### 2. Drill Down to Specific Components
- ALB metrics for load balancer issues
- EC2 metrics for instance issues
- Database metrics for data layer issues
- Application metrics for code issues

### 3. Use New Relic Query Language (NRQL)
```nrql
-- Find slow transactions
SELECT name, percentile(duration, 95) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
AND duration > 1000 
FACET name 
ORDER BY percentile(duration, 95) DESC

-- Check error rates by endpoint
SELECT percentage(count(*), WHERE error IS true) 
FROM Transaction 
WHERE appName = 'NR-PM-Exercise' 
FACET request.uri 
TIMESERIES

-- Database performance issues
SELECT average(meanTime) 
FROM PostgresqlSample 
WHERE dbName = 'nrpmexercise' 
AND metricName = 'pg_stat_database' 
TIMESERIES
```

### 4. Use Distributed Tracing
- Trace requests from ALB to application
- Identify bottlenecks in the request flow
- Check for external service dependencies

### 5. Check Logs
```nrql
-- Application logs
SELECT * FROM Log 
WHERE service_name = 'NR-PM-Exercise' 
AND level = 'ERROR' 
ORDER BY timestamp DESC 
LIMIT 100

-- Infrastructure logs
SELECT * FROM Log 
WHERE hostname LIKE '%nr-pm-ec2%' 
AND level = 'ERROR' 
ORDER BY timestamp DESC 
LIMIT 100
```

## Alert Response Procedures

### Critical Alerts
1. **Immediate Response:**
   - Acknowledge the alert
   - Check New Relic dashboard
   - Identify affected components

2. **Investigation:**
   - Use NRQL queries to drill down
   - Check recent changes
   - Review error logs

3. **Resolution:**
   - Implement fix
   - Monitor metrics
   - Update runbook

### Warning Alerts
1. **Monitor Trends:**
   - Check if metrics are improving
   - Look for patterns
   - Prepare for escalation

2. **Proactive Investigation:**
   - Review capacity planning
   - Check for potential issues
   - Update monitoring thresholds

## Performance Optimization

### Application Level
- Optimize database queries
- Implement caching strategies
- Review code performance
- Monitor memory usage

### Infrastructure Level
- Right-size EC2 instances
- Optimize ALB configuration
- Review RDS performance
- Implement auto-scaling

### Monitoring Level
- Fine-tune alert thresholds
- Add custom metrics
- Improve dashboard visibility
- Enhance runbook documentation

## Best Practices

1. **Proactive Monitoring:**
   - Set up comprehensive dashboards
   - Configure appropriate alert thresholds
   - Regular capacity planning

2. **Incident Response:**
   - Follow runbook procedures
   - Document all actions taken
   - Conduct post-incident reviews

3. **Continuous Improvement:**
   - Update monitoring based on incidents
   - Refine alert policies
   - Enhance troubleshooting procedures

4. **Team Collaboration:**
   - Share knowledge and runbooks
   - Conduct regular training
   - Maintain up-to-date documentation
