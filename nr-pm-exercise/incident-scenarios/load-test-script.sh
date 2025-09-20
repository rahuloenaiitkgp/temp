#!/bin/bash

# Load Testing Script for New Relic PM Exercise
# This script simulates high load scenarios to test New Relic monitoring and alerting

set -e

# Configuration
APP_URL="${APP_URL:-http://localhost:8080}"
CONCURRENT_USERS="${CONCURRENT_USERS:-50}"
DURATION="${DURATION:-300}"  # 5 minutes
RAMP_UP_TIME="${RAMP_UP_TIME:-60}"  # 1 minute

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting Load Test for New Relic PM Exercise${NC}"
echo "App URL: $APP_URL"
echo "Concurrent Users: $CONCURRENT_USERS"
echo "Duration: $DURATION seconds"
echo "Ramp-up Time: $RAMP_UP_TIME seconds"
echo ""

# Check if application is running
echo -e "${YELLOW}Checking application health...${NC}"
if ! curl -f -s "$APP_URL/actuator/health" > /dev/null; then
    echo -e "${RED}Application is not responding. Please start the application first.${NC}"
    exit 1
fi
echo -e "${GREEN}Application is healthy${NC}"

# Install Apache Bench if not present
if ! command -v ab &> /dev/null; then
    echo -e "${YELLOW}Installing Apache Bench...${NC}"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        brew install httpd
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        sudo apt-get update && sudo apt-get install -y apache2-utils
    fi
fi

# Create test data
echo -e "${YELLOW}Creating test data...${NC}"
create_test_data() {
    # Create some test users
    for i in {1..10}; do
        curl -s -X POST "$APP_URL/api/users" \
            -H "Content-Type: application/json" \
            -d "{
                \"username\": \"testuser$i\",
                \"email\": \"testuser$i@example.com\",
                \"firstName\": \"Test\",
                \"lastName\": \"User$i\"
            }" > /dev/null
    done
    echo -e "${GREEN}Test data created${NC}"
}

create_test_data

# Scenario 1: Normal Load Test
echo -e "${YELLOW}Scenario 1: Normal Load Test${NC}"
echo "Testing normal load with $CONCURRENT_USERS concurrent users for $DURATION seconds..."

ab -n $((CONCURRENT_USERS * 10)) -c $CONCURRENT_USERS -H "Accept: application/json" \
   "$APP_URL/api/users" > normal_load_results.txt 2>&1

echo -e "${GREEN}Normal load test completed. Results saved to normal_load_results.txt${NC}"

# Scenario 2: High Load Test (Network Bottleneck Simulation)
echo -e "${YELLOW}Scenario 2: High Load Test - Network Bottleneck Simulation${NC}"
echo "Simulating network bottleneck with high concurrent requests..."

# Increase concurrent users significantly
HIGH_CONCURRENT_USERS=$((CONCURRENT_USERS * 3))
HIGH_DURATION=$((DURATION / 2))

ab -n $((HIGH_CONCURRENT_USERS * 20)) -c $HIGH_CONCURRENT_USERS -H "Accept: application/json" \
   "$APP_URL/api/users" > high_load_results.txt 2>&1

echo -e "${GREEN}High load test completed. Results saved to high_load_results.txt${NC}"

# Scenario 3: Burst Load Test
echo -e "${YELLOW}Scenario 3: Burst Load Test${NC}"
echo "Simulating burst traffic pattern..."

# Simulate burst pattern with multiple waves
for wave in {1..5}; do
    echo "Burst wave $wave/5"
    ab -n $((CONCURRENT_USERS * 5)) -c $CONCURRENT_USERS -H "Accept: application/json" \
       "$APP_URL/api/users" > /dev/null 2>&1
    sleep 10
done

echo -e "${GREEN}Burst load test completed${NC}"

# Scenario 4: Slow Query Simulation
echo -e "${YELLOW}Scenario 4: Slow Query Simulation${NC}"
echo "Simulating slow database queries..."

# Test endpoints that might cause slow queries
ab -n 100 -c 10 -H "Accept: application/json" \
   "$APP_URL/api/users/recent?days=30" > slow_query_results.txt 2>&1

ab -n 100 -c 10 -H "Accept: application/json" \
   "$APP_URL/api/users/stats/domain?domain=example.com" > slow_query_results2.txt 2>&1

echo -e "${GREEN}Slow query simulation completed${NC}"

# Scenario 5: Error Rate Simulation
echo -e "${YELLOW}Scenario 5: Error Rate Simulation${NC}"
echo "Simulating high error rate with invalid requests..."

# Mix valid and invalid requests
for i in {1..50}; do
    # Valid request
    curl -s "$APP_URL/api/users/$i" > /dev/null &
    
    # Invalid request (should cause 404)
    curl -s "$APP_URL/api/users/invalid$i" > /dev/null &
    
    # Wait for some requests to complete
    if (( i % 10 == 0 )); then
        wait
    fi
done

wait
echo -e "${GREEN}Error rate simulation completed${NC}"

# Scenario 6: Memory Pressure Simulation
echo -e "${YELLOW}Scenario 6: Memory Pressure Simulation${NC}"
echo "Simulating memory pressure with large data requests..."

# Request large datasets
ab -n 50 -c 5 -H "Accept: application/json" \
   "$APP_URL/api/users" > memory_pressure_results.txt 2>&1

echo -e "${GREEN}Memory pressure simulation completed${NC}"

# Scenario 7: ALB Configuration Change Simulation
echo -e "${YELLOW}Scenario 7: ALB Configuration Change Simulation${NC}"
echo "Simulating ALB configuration issues with connection timeouts..."

# Simulate connection timeouts by making requests with very short timeout
for i in {1..100}; do
    timeout 1s curl -s "$APP_URL/api/users" > /dev/null 2>&1 || true
    sleep 0.1
done

echo -e "${GREEN}ALB configuration simulation completed${NC}"

# Generate summary report
echo -e "${YELLOW}Generating test summary...${NC}"

cat > load_test_summary.txt << EOF
New Relic PM Exercise - Load Test Summary
==========================================

Test Configuration:
- App URL: $APP_URL
- Concurrent Users: $CONCURRENT_USERS
- Test Duration: $DURATION seconds
- Ramp-up Time: $RAMP_UP_TIME seconds

Test Scenarios Executed:
1. Normal Load Test
2. High Load Test (Network Bottleneck)
3. Burst Load Test
4. Slow Query Simulation
5. Error Rate Simulation
6. Memory Pressure Simulation
7. ALB Configuration Change Simulation

Results Files:
- normal_load_results.txt
- high_load_results.txt
- slow_query_results.txt
- slow_query_results2.txt
- memory_pressure_results.txt

Next Steps:
1. Check New Relic dashboard for performance metrics
2. Review alert policies for triggered alerts
3. Analyze error rates and response times
4. Investigate any performance bottlenecks
5. Test troubleshooting procedures

EOF

echo -e "${GREEN}Load test completed successfully!${NC}"
echo -e "${YELLOW}Check the following files for detailed results:${NC}"
echo "- load_test_summary.txt"
echo "- normal_load_results.txt"
echo "- high_load_results.txt"
echo "- slow_query_results.txt"
echo "- memory_pressure_results.txt"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Check New Relic dashboard for performance metrics"
echo "2. Review alert policies for triggered alerts"
echo "3. Analyze error rates and response times"
echo "4. Investigate any performance bottlenecks"
echo "5. Test troubleshooting procedures"
