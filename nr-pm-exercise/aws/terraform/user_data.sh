#!/bin/bash

# User Data Script for EC2 Instance
# This script installs Docker, New Relic Infrastructure Agent, and deploys the application

set -e

# Update system
yum update -y

# Install Docker
yum install -y docker
systemctl start docker
systemctl enable docker
usermod -a -G docker ec2-user

# Install Docker Compose
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Install New Relic Infrastructure Agent
curl -Ls https://download.newrelic.com/install/newrelic-cli/scripts/install.sh | bash && \
  sudo NEW_RELIC_API_KEY="${new_relic_license_key}" NEW_RELIC_ACCOUNT_ID=$(curl -s https://api.newrelic.com/api/v1/accounts -H "X-Api-Key:${new_relic_license_key}" | jq -r '.accounts[0].id') /usr/local/bin/newrelic install

# Configure New Relic Infrastructure Agent
cat > /etc/newrelic-infra.yml << EOF
license_key: ${new_relic_license_key}
display_name: nr-pm-ec2-instance
log_file: /var/log/newrelic-infra/newrelic-infra.log
log_level: info
custom_attributes:
  environment: development
  project: nr-pm-exercise
  instance_type: $(curl -s http://169.254.169.254/latest/meta-data/instance-type)
  availability_zone: $(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)
EOF

# Start New Relic Infrastructure Agent
systemctl start newrelic-infra
systemctl enable newrelic-infra

# Create application directory
mkdir -p /opt/nr-pm-exercise
cd /opt/nr-pm-exercise

# Create Docker Compose file for the application
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  app:
    image: openjdk:17-jre-slim
    container_name: nr-pm-app
    environment:
      - DB_HOST=${rds_endpoint}
      - DB_PORT=5432
      - DB_NAME=nrpmexercise
      - DB_USERNAME=postgres
      - DB_PASSWORD=${rds_password}
      - NEW_RELIC_APP_NAME=NR-PM-Exercise
      - NEW_RELIC_LICENSE_KEY=${new_relic_license_key}
      - ENVIRONMENT=production
      - JAVA_OPTS=-javaagent:/opt/newrelic.jar -Dnewrelic.config.file=/app/newrelic.yml
    ports:
      - "8080:8080"
    volumes:
      - ./app.jar:/app/app.jar
      - ./newrelic.jar:/opt/newrelic.jar
      - ./newrelic.yml:/app/newrelic.yml
      - ./logs:/app/logs
    restart: unless-stopped
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080/actuator/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s
EOF

# Download New Relic Java Agent
wget -O newrelic.jar https://download.newrelic.com/newrelic/java-agent/newrelic-agent/current/newrelic.jar

# Create New Relic configuration
cat > newrelic.yml << EOF
app_name: NR-PM-Exercise
license_key: ${new_relic_license_key}
log_level: info
log_file_name: newrelic.log
log_file_path: logs/
log_daily: true
distributed_tracing:
  enabled: true
transaction_tracer:
  enabled: true
  record_sql: obfuscated
  explain_threshold: 500
error_collector:
  enabled: true
browser_monitoring:
  auto_instrument: true
custom_attributes:
  environment: production
  region: us-east-1
  instance_id: $(curl -s http://169.254.169.254/latest/meta-data/instance-id)
labels:
  environment: production
  team: platform-engineering
  project: nr-pm-exercise
jvm:
  metrics: true
datastore_tracer:
  instance_reporting:
    enabled: true
  database_name_reporting:
    enabled: true
external_tracer:
  enabled: true
thread_profiler:
  enabled: true
memory_profiler:
  enabled: true
cpu_profiler:
  enabled: true
application_logging:
  enabled: true
  forwarding:
    enabled: true
    max_samples_stored: 10000
  metrics:
    enabled: true
  local_decorating:
    enabled: true
infrastructure:
  enabled: true
EOF

# Create logs directory
mkdir -p logs

# Note: The application JAR file would need to be uploaded separately
# For now, we'll create a placeholder
echo "Application JAR file needs to be uploaded to /opt/nr-pm-exercise/app.jar"

# Create a simple health check script
cat > health_check.sh << 'EOF'
#!/bin/bash
curl -f http://localhost:8080/actuator/health || exit 1
EOF

chmod +x health_check.sh

# Install curl for health checks
yum install -y curl

# Create systemd service for the application
cat > /etc/systemd/system/nr-pm-app.service << 'EOF'
[Unit]
Description=New Relic PM Exercise Application
After=docker.service
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/nr-pm-exercise
ExecStart=/usr/local/bin/docker-compose up -d
ExecStop=/usr/local/bin/docker-compose down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
EOF

# Enable the service
systemctl daemon-reload
systemctl enable nr-pm-app

# Create CloudWatch agent configuration
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json << 'EOF'
{
  "metrics": {
    "namespace": "NR-PM-Exercise",
    "metrics_collected": {
      "cpu": {
        "measurement": ["cpu_usage_idle", "cpu_usage_iowait", "cpu_usage_user", "cpu_usage_system"],
        "metrics_collection_interval": 60
      },
      "disk": {
        "measurement": ["used_percent"],
        "metrics_collection_interval": 60,
        "resources": ["*"]
      },
      "diskio": {
        "measurement": ["io_time"],
        "metrics_collection_interval": 60,
        "resources": ["*"]
      },
      "mem": {
        "measurement": ["mem_used_percent"],
        "metrics_collection_interval": 60
      },
      "netstat": {
        "measurement": ["tcp_established", "tcp_time_wait"],
        "metrics_collection_interval": 60
      },
      "swap": {
        "measurement": ["swap_used_percent"],
        "metrics_collection_interval": 60
      }
    }
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/opt/nr-pm-exercise/logs/newrelic.log",
            "log_group_name": "/aws/ec2/nr-pm-exercise/newrelic",
            "log_stream_name": "{instance_id}"
          },
          {
            "file_path": "/var/log/messages",
            "log_group_name": "/aws/ec2/nr-pm-exercise/system",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  }
}
EOF

# Install CloudWatch agent
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm

# Start CloudWatch agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
  -s

echo "User data script completed successfully"
