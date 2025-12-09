#!/bin/bash

# Create WSO2 configuration directories
mkdir -p wso2-am/{conf,api-definitions}

# Copy configuration files
cp wso2-am/conf/deployment.toml wso2-am/conf/

# Start WSO2
docker-compose -f wso2-docker-compose.yml up -d

echo "WSO2 API Gateway is starting..."
echo "Access the management console at: https://localhost:9443/carbon"
echo "Default credentials: admin/admin"