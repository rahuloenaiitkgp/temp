# New Relic PM Exercise - Complete Implementation Guide

This repository contains a comprehensive implementation of the New Relic Product Manager exercise, demonstrating hands-on experience with New Relic's monitoring and observability platform.

## 🎯 Exercise Overview

The exercise demonstrates key aspects of being a PM at New Relic:
- Hands-on product experience with New Relic APM
- AWS infrastructure monitoring with New Relic
- Database monitoring with New Relic OHI
- Custom dashboard creation
- Incident troubleshooting and root cause analysis

## 🏗️ Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Internet      │    │   ALB           │    │   EC2 Instance  │
│   Users         │───▶│   (Load Balancer)│───▶│   Spring Boot   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                │                        │
                                │                        │
                                ▼                        ▼
                       ┌─────────────────┐    ┌─────────────────┐
                       │   VPC           │    │   RDS PostgreSQL│
                       │   (Private)     │    │   (Database)    │
                       └─────────────────┘    └─────────────────┘
                                │
                                ▼
                       ┌─────────────────┐
                       │   New Relic     │
                       │   Monitoring    │
                       └─────────────────┘
```

## 📁 Project Structure

```
nr-pm-exercise/
├── src/main/java/com/newrelic/nrpmexercise/
│   ├── NrPmExerciseApplication.java      # Main Spring Boot application
│   ├── model/User.java                   # User entity for database operations
│   ├── repository/UserRepository.java    # JPA repository with custom queries
│   ├── service/UserService.java          # Business logic with caching
│   └── controller/UserController.java    # REST API endpoints
├── src/main/resources/
│   └── application.yml                   # Spring Boot configuration
├── newrelic.yml                          # New Relic APM configuration
├── newrelic-infra/
│   ├── infrastructure-config.yml         # Infrastructure agent config
│   └── postgres-config.yml              # PostgreSQL OHI config
├── aws/terraform/
│   ├── main.tf                          # AWS infrastructure definition
│   ├── variables.tf                     # Terraform variables
│   ├── outputs.tf                       # Terraform outputs
│   ├── user_data.sh                     # EC2 initialization script
│   └── terraform.tfvars.example         # Example variables file
├── newrelic-dashboard/
│   └── nr-pm-dashboard.json             # Custom dashboard configuration
├── newrelic-alerts/
│   └── alert-policies.json              # Alert policies configuration
├── incident-scenarios/
│   ├── load-test-script.sh              # Load testing script
│   ├── troubleshooting-guide.md         # Troubleshooting procedures
│   └── nrql-queries.md                  # Useful NRQL queries
├── Dockerfile                           # Docker configuration
├── docker-compose.yml                   # Local development setup
└── README.md                            # This file
```

## 🚀 Quick Start

### Prerequisites

- Java 17+
- Maven 3.6+
- Docker & Docker Compose
- AWS CLI configured
- Terraform 1.0+
- New Relic account (free tier)

### 1. New Relic Setup

1. **Sign up for New Relic Free Tier:**
   - Go to [newrelic.com](https://newrelic.com)
   - Create a free account
   - Note your license key

2. **Configure New Relic:**
   ```bash
   export NEW_RELIC_LICENSE_KEY="your-license-key-here"
   export NEW_RELIC_APP_NAME="NR-PM-Exercise"
   ```

### 2. Local Development

1. **Clone and build:**
   ```bash
   git clone <repository-url>
   cd nr-pm-exercise
   mvn clean package
   ```

2. **Run with Docker Compose:**
   ```bash
   docker-compose up -d
   ```

3. **Access the application:**
   - Application: http://localhost:8080
   - Health check: http://localhost:8080/actuator/health
   - API docs: http://localhost:8080/api/users

### 3. AWS Deployment

1. **Configure AWS:**
   ```bash
   cp aws/terraform/terraform.tfvars.example aws/terraform/terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

2. **Deploy infrastructure:**
   ```bash
   cd aws/terraform
   terraform init
   terraform plan
   terraform apply
   ```

3. **Deploy application:**
   ```bash
   # Build and push Docker image
   docker build -t nr-pm-exercise .
   # Deploy to EC2 (see user_data.sh for details)
   ```

## 🔧 Component Details

### Spring Boot Application

**Purpose:** Demonstrates New Relic APM instrumentation with realistic application patterns.

**Key Features:**
- RESTful API with CRUD operations
- JPA/Hibernate with PostgreSQL
- Caching with Caffeine
- Health checks and metrics
- Error handling and logging
- Custom business logic

**New Relic Integration:**
- Automatic transaction tracing
- Database query monitoring
- Cache performance tracking
- Custom metrics and attributes
- Error tracking and alerting

**Configuration Files:**
- `application.yml`: Spring Boot configuration
- `newrelic.yml`: New Relic APM agent configuration

### AWS Infrastructure

**Purpose:** Creates production-like AWS environment with proper networking and security.

**Components:**
- **VPC:** Isolated network environment
- **Public Subnets:** For ALB and NAT Gateway
- **Private Subnets:** For RDS database
- **EC2 Instance:** Application server with New Relic agents
- **RDS PostgreSQL:** Managed database service
- **ALB:** Application Load Balancer for high availability
- **Security Groups:** Network security rules

**New Relic Integration:**
- AWS CloudWatch metrics
- EC2 system metrics
- RDS performance metrics
- ALB request metrics
- VPC flow logs

**Configuration Files:**
- `main.tf`: Infrastructure definition
- `variables.tf`: Input variables
- `outputs.tf`: Output values
- `user_data.sh`: EC2 initialization

### Database Monitoring (OHI)

**Purpose:** Monitors PostgreSQL performance and health using New Relic On-Host Integration.

**Key Metrics:**
- Connection counts and performance
- Query execution times
- Database size and growth
- Custom business metrics
- Slow query identification

**Configuration Files:**
- `postgres-config.yml`: PostgreSQL OHI configuration
- `infrastructure-config.yml`: Infrastructure agent configuration

### Custom Dashboard

**Purpose:** Provides comprehensive view of application and infrastructure health.

**Dashboard Pages:**
1. **Overview:** Application health, response time, throughput, error rate
2. **Infrastructure:** EC2 CPU, memory, disk, network metrics
3. **Database:** PostgreSQL connections, query performance, RDS metrics
4. **AWS Services:** ALB metrics, RDS performance, VPC monitoring
5. **Network & VPC:** Flow logs, subnet utilization, security groups
6. **Alerts & Incidents:** Active alerts and recent incidents

**Configuration Files:**
- `nr-pm-dashboard.json`: Dashboard definition

### Alert Policies

**Purpose:** Proactive monitoring and incident detection.

**Alert Categories:**
- **Application Performance:** Response time, error rate, throughput
- **Infrastructure Health:** CPU, memory, disk usage
- **Database Performance:** Connections, query performance, RDS metrics
- **AWS Services:** ALB health, RDS performance, storage

**Configuration Files:**
- `alert-policies.json`: Alert policy definitions

### Incident Scenarios

**Purpose:** Demonstrates troubleshooting capabilities with realistic scenarios.

**Scenarios:**
1. **Network Bottleneck:** High load causing ALB performance issues
2. **ALB Configuration:** Misconfigured load balancer affecting connectivity
3. **Database Performance:** Slow queries impacting response times
4. **Memory Pressure:** High memory usage causing application issues
5. **Error Rate Spikes:** High error rates requiring investigation

**Configuration Files:**
- `load-test-script.sh`: Automated load testing
- `troubleshooting-guide.md`: Step-by-step troubleshooting
- `nrql-queries.md`: Useful NRQL queries

## 📊 Monitoring Strategy

### Golden Metrics

**Application Level:**
- **Response Time:** 95th percentile response time
- **Throughput:** Requests per minute
- **Error Rate:** Percentage of failed requests
- **Availability:** Service uptime percentage

**Infrastructure Level:**
- **CPU Utilization:** Average CPU usage
- **Memory Usage:** Memory consumption percentage
- **Disk I/O:** Disk read/write operations
- **Network I/O:** Network traffic volume

**Database Level:**
- **Connection Count:** Active database connections
- **Query Performance:** Average query execution time
- **Database Size:** Storage usage and growth
- **RDS Metrics:** CPU, memory, storage, connections

**AWS Services Level:**
- **ALB Metrics:** Request count, response time, target health
- **RDS Metrics:** CPU, memory, storage, connections
- **VPC Metrics:** Flow logs, subnet utilization

### Alerting Strategy

**Critical Alerts:**
- Application down (0% availability)
- High error rate (>5%)
- High response time (>2 seconds)
- Infrastructure resource exhaustion

**Warning Alerts:**
- Performance degradation trends
- Resource usage approaching limits
- Configuration changes
- Capacity planning needs

## 🔍 Troubleshooting Guide

### Common Issues

1. **High Response Times:**
   - Check ALB target health
   - Review EC2 resource usage
   - Analyze database query performance
   - Check for network bottlenecks

2. **High Error Rates:**
   - Review application logs
   - Check database connectivity
   - Verify ALB configuration
   - Analyze error patterns

3. **Infrastructure Issues:**
   - Monitor resource utilization
   - Check security group rules
   - Verify network connectivity
   - Review capacity planning

### NRQL Queries

Use the provided NRQL queries in `incident-scenarios/nrql-queries.md` for:
- Performance analysis
- Error investigation
- Capacity planning
- Root cause analysis

## 🧪 Testing Scenarios

### Load Testing

Run the load testing script to simulate various scenarios:

```bash
chmod +x incident-scenarios/load-test-script.sh
./incident-scenarios/load-test-script.sh
```

**Test Scenarios:**
- Normal load testing
- High load (network bottleneck simulation)
- Burst traffic patterns
- Slow query simulation
- Error rate simulation
- Memory pressure testing
- ALB configuration issues

### Monitoring Validation

After running tests, validate:
- New Relic dashboard updates
- Alert policy triggers
- Metric collection accuracy
- Troubleshooting procedures

## 📈 Performance Optimization

### Application Optimization
- Database query optimization
- Caching strategy implementation
- Code performance improvements
- Memory usage optimization

### Infrastructure Optimization
- Right-sizing EC2 instances
- ALB configuration tuning
- RDS performance optimization
- Auto-scaling implementation

### Monitoring Optimization
- Alert threshold tuning
- Custom metric creation
- Dashboard enhancement
- Runbook improvement

## 🔒 Security Considerations

- Secure database connections
- Network security groups
- IAM role permissions
- Secrets management
- SSL/TLS configuration

## 📚 Learning Outcomes

This exercise demonstrates:

1. **New Relic APM:** Application performance monitoring
2. **Infrastructure Monitoring:** System and cloud resource monitoring
3. **Database Monitoring:** PostgreSQL performance and health
4. **AWS Integration:** Cloud service monitoring
5. **Dashboard Creation:** Custom monitoring dashboards
6. **Alerting:** Proactive incident detection
7. **Troubleshooting:** Root cause analysis and resolution
8. **Load Testing:** Performance validation and testing

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests and documentation
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For questions or issues:
1. Check the troubleshooting guide
2. Review the NRQL queries
3. Check New Relic documentation
4. Create an issue in the repository

## 🎯 Next Steps

1. **Deploy to AWS:** Use Terraform to create infrastructure
2. **Configure Monitoring:** Set up New Relic agents and integrations
3. **Create Dashboards:** Import dashboard configuration
4. **Set Up Alerts:** Configure alert policies
5. **Run Tests:** Execute load testing scenarios
6. **Troubleshoot:** Practice incident response procedures
7. **Optimize:** Improve performance based on monitoring data

---

**Note:** This exercise demonstrates real-world New Relic PM skills including hands-on product experience, competitive analysis, user empathy, and technical depth required for the role.
