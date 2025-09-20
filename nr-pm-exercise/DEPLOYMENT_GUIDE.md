# New Relic PM Exercise - Deployment Guide

This guide provides step-by-step instructions for deploying the New Relic PM Exercise application and infrastructure.

## 🎯 Deployment Overview

The deployment consists of:
1. **New Relic Account Setup**
2. **AWS Infrastructure Deployment**
3. **Application Deployment**
4. **Monitoring Configuration**
5. **Testing and Validation**

## 📋 Prerequisites

### Required Tools
- [AWS CLI](https://aws.amazon.com/cli/) (v2.0+)
- [Terraform](https://terraform.io/) (v1.0+)
- [Docker](https://docker.com/) (v20.0+)
- [Java](https://openjdk.java.net/) (v17+)
- [Maven](https://maven.apache.org/) (v3.6+)
- [Git](https://git-scm.com/)

### Required Accounts
- AWS Account (free tier eligible)
- New Relic Account (free tier)

### Required Permissions
- AWS IAM permissions for EC2, RDS, VPC, ALB
- New Relic admin permissions

## 🚀 Step-by-Step Deployment

### Step 1: New Relic Account Setup

1. **Create New Relic Account:**
   ```bash
   # Visit https://newrelic.com
   # Sign up for free tier account
   # Complete email verification
   ```

2. **Get License Key:**
   ```bash
   # Go to Account Settings > API Keys
   # Copy your license key
   export NEW_RELIC_LICENSE_KEY="your-license-key-here"
   ```

3. **Create API Key:**
   ```bash
   # Go to Account Settings > API Keys
   # Create new API key for Terraform
   export NEW_RELIC_API_KEY="your-api-key-here"
   ```

### Step 2: AWS Account Setup

1. **Configure AWS CLI:**
   ```bash
   aws configure
   # Enter your AWS Access Key ID
   # Enter your AWS Secret Access Key
   # Enter your default region (e.g., us-east-1)
   # Enter your default output format (json)
   ```

2. **Create EC2 Key Pair:**
   ```bash
   aws ec2 create-key-pair --key-name nr-pm-exercise-key --query 'KeyMaterial' --output text > nr-pm-exercise-key.pem
   chmod 400 nr-pm-exercise-key.pem
   ```

3. **Verify AWS Access:**
   ```bash
   aws sts get-caller-identity
   ```

### Step 3: Infrastructure Deployment

1. **Clone Repository:**
   ```bash
   git clone <repository-url>
   cd nr-pm-exercise
   ```

2. **Configure Terraform Variables:**
   ```bash
   cd aws/terraform
   cp terraform.tfvars.example terraform.tfvars
   ```

3. **Edit terraform.tfvars:**
   ```hcl
   aws_region = "us-east-1"
   environment = "development"
   vpc_cidr = "10.0.0.0/16"
   public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
   private_subnet_cidrs = ["10.0.10.0/24", "10.0.20.0/24"]
   ec2_instance_type = "t3.medium"
   rds_instance_class = "db.t3.micro"
   rds_password = "YourSecurePassword123!"
   key_pair_name = "nr-pm-exercise-key"
   new_relic_license_key = "your-new-relic-license-key"
   ```

4. **Initialize Terraform:**
   ```bash
   terraform init
   ```

5. **Plan Deployment:**
   ```bash
   terraform plan
   ```

6. **Deploy Infrastructure:**
   ```bash
   terraform apply
   # Type 'yes' when prompted
   ```

7. **Note Output Values:**
   ```bash
   # Save these values for later use
   terraform output
   ```

### Step 4: Application Deployment

1. **Build Application:**
   ```bash
   cd ../..
   mvn clean package -DskipTests
   ```

2. **Build Docker Image:**
   ```bash
   docker build -t nr-pm-exercise .
   ```

3. **Upload to EC2:**
   ```bash
   # Get EC2 public IP from Terraform output
   EC2_IP=$(terraform -chdir=aws/terraform output -raw ec2_public_ip)
   
   # Copy application files to EC2
   scp -i aws/terraform/nr-pm-exercise-key.pem target/*.jar ec2-user@$EC2_IP:/opt/nr-pm-exercise/
   scp -i aws/terraform/nr-pm-exercise-key.pem newrelic.yml ec2-user@$EC2_IP:/opt/nr-pm-exercise/
   scp -i aws/terraform/nr-pm-exercise-key.pem newrelic-infra/*.yml ec2-user@$EC2_IP:/opt/nr-pm-exercise/
   ```

4. **Start Application on EC2:**
   ```bash
   ssh -i aws/terraform/nr-pm-exercise-key.pem ec2-user@$EC2_IP
   
   # On EC2 instance
   cd /opt/nr-pm-exercise
   sudo systemctl start nr-pm-app
   sudo systemctl enable nr-pm-app
   ```

### Step 5: Monitoring Configuration

1. **Verify New Relic APM:**
   ```bash
   # Check New Relic UI for application data
   # Go to APM & Services > Applications
   # Look for "NR-PM-Exercise" application
   ```

2. **Verify Infrastructure Monitoring:**
   ```bash
   # Check New Relic UI for infrastructure data
   # Go to Infrastructure > Hosts
   # Look for your EC2 instance
   ```

3. **Verify Database Monitoring:**
   ```bash
   # Check New Relic UI for database data
   # Go to Infrastructure > Databases
   # Look for PostgreSQL database
   ```

4. **Import Dashboard:**
   ```bash
   # Go to New Relic UI > Dashboards
   # Click "Import dashboard"
   # Upload newrelic-dashboard/nr-pm-dashboard.json
   ```

5. **Configure Alert Policies:**
   ```bash
   # Go to New Relic UI > Alerts & AI > Alert Policies
   # Create new policies using newrelic-alerts/alert-policies.json
   ```

### Step 6: Testing and Validation

1. **Health Check:**
   ```bash
   # Get ALB DNS name from Terraform output
   ALB_DNS=$(terraform -chdir=aws/terraform output -raw alb_dns_name)
   
   # Test application health
   curl http://$ALB_DNS/actuator/health
   ```

2. **API Testing:**
   ```bash
   # Test API endpoints
   curl http://$ALB_DNS/api/users
   curl -X POST http://$ALB_DNS/api/users \
     -H "Content-Type: application/json" \
     -d '{"username":"testuser","email":"test@example.com","firstName":"Test","lastName":"User"}'
   ```

3. **Load Testing:**
   ```bash
   # Run load test script
   chmod +x incident-scenarios/load-test-script.sh
   APP_URL=http://$ALB_DNS ./incident-scenarios/load-test-script.sh
   ```

4. **Monitor Dashboard:**
   ```bash
   # Check New Relic dashboard for metrics
   # Verify all widgets are populated
   # Check for any alerts
   ```

## 🔧 Configuration Details

### Environment Variables

**EC2 Instance:**
```bash
export DB_HOST="your-rds-endpoint"
export DB_PORT="5432"
export DB_NAME="nrpmexercise"
export DB_USERNAME="postgres"
export DB_PASSWORD="your-rds-password"
export NEW_RELIC_APP_NAME="NR-PM-Exercise"
export NEW_RELIC_LICENSE_KEY="your-license-key"
export ENVIRONMENT="production"
```

**New Relic Agent:**
```bash
export NEW_RELIC_APP_NAME="NR-PM-Exercise"
export NEW_RELIC_LICENSE_KEY="your-license-key"
export NEW_RELIC_LOG_LEVEL="info"
```

### Security Groups

**ALB Security Group:**
- Inbound: HTTP (80), HTTPS (443) from 0.0.0.0/0
- Outbound: All traffic

**EC2 Security Group:**
- Inbound: HTTP (8080) from ALB, SSH (22) from 0.0.0.0/0
- Outbound: All traffic

**RDS Security Group:**
- Inbound: PostgreSQL (5432) from EC2
- Outbound: None

### Network Configuration

**VPC:**
- CIDR: 10.0.0.0/16
- DNS resolution: Enabled
- DNS hostnames: Enabled

**Public Subnets:**
- CIDR: 10.0.1.0/24, 10.0.2.0/24
- Auto-assign public IP: Enabled

**Private Subnets:**
- CIDR: 10.0.10.0/24, 10.0.20.0/24
- Auto-assign public IP: Disabled

## 🚨 Troubleshooting

### Common Issues

1. **Application Not Starting:**
   ```bash
   # Check application logs
   sudo journalctl -u nr-pm-app -f
   
   # Check Docker logs
   sudo docker logs nr-pm-app
   ```

2. **Database Connection Issues:**
   ```bash
   # Check RDS endpoint
   terraform -chdir=aws/terraform output rds_endpoint
   
   # Test database connectivity
   psql -h your-rds-endpoint -U postgres -d nrpmexercise
   ```

3. **New Relic Not Receiving Data:**
   ```bash
   # Check New Relic agent logs
   sudo tail -f /var/log/newrelic-infra/newrelic-infra.log
   
   # Verify license key
   grep -r "license_key" /etc/newrelic-infra/
   ```

4. **ALB Health Check Failures:**
   ```bash
   # Check target group health
   aws elbv2 describe-target-health --target-group-arn your-target-group-arn
   
   # Check security group rules
   aws ec2 describe-security-groups --group-ids your-security-group-id
   ```

### Log Locations

**Application Logs:**
- `/opt/nr-pm-exercise/logs/application.log`
- `/opt/nr-pm-exercise/logs/newrelic.log`

**System Logs:**
- `/var/log/messages`
- `/var/log/secure`

**New Relic Logs:**
- `/var/log/newrelic-infra/newrelic-infra.log`

## 📊 Monitoring Validation

### New Relic APM
- [ ] Application appears in APM & Services
- [ ] Transactions are being recorded
- [ ] Database queries are monitored
- [ ] Error rates are tracked
- [ ] Response times are measured

### Infrastructure Monitoring
- [ ] EC2 instance appears in Infrastructure
- [ ] System metrics are collected
- [ ] Database metrics are available
- [ ] AWS metrics are integrated

### Custom Dashboard
- [ ] Dashboard is imported successfully
- [ ] All widgets show data
- [ ] Metrics are updating in real-time
- [ ] No error messages in widgets

### Alert Policies
- [ ] Alert policies are created
- [ ] Notification channels are configured
- [ ] Alerts are being evaluated
- [ ] Test alerts are working

## 🔄 Maintenance

### Regular Tasks
- Monitor dashboard for anomalies
- Review alert policies
- Update application dependencies
- Scale resources as needed
- Backup database regularly

### Updates
- Update New Relic agents
- Apply security patches
- Update application code
- Refresh infrastructure

## 🧹 Cleanup

### Remove Infrastructure
```bash
cd aws/terraform
terraform destroy
# Type 'yes' when prompted
```

### Remove New Relic Data
- Delete application from APM
- Remove infrastructure hosts
- Delete custom dashboards
- Remove alert policies

## 📚 Additional Resources

- [New Relic Documentation](https://docs.newrelic.com/)
- [AWS Documentation](https://docs.aws.amazon.com/)
- [Terraform Documentation](https://terraform.io/docs/)
- [Spring Boot Documentation](https://spring.io/projects/spring-boot)

## 🆘 Support

If you encounter issues:
1. Check the troubleshooting section
2. Review logs for error messages
3. Verify configuration settings
4. Check New Relic documentation
5. Create an issue in the repository

---

**Note:** This deployment guide assumes basic familiarity with AWS, Terraform, and New Relic. Adjust commands and configurations based on your specific environment and requirements.
