#!/bin/bash

# Wait for WSO2 to start
echo "Waiting for WSO2 to start..."
sleep 60

# Import APIs to WSO2
# This would typically be done through the WSO2 REST API or CLI
# For now, we'll just show the commands that would be used

echo "APIs to import:"
echo "1. Auth API - /auth/1.0.0"
echo "2. Device API - /devices/1.0.0" 
echo "3. Data API - /data/1.0.0"
echo "4. Alert API - /alerts/1.0.0"

echo "Use WSO2 Publisher UI at https://localhost:9443/publisher to import API definitions"
echo "API definitions are located in wso2-am/api-definitions/"

# Example curl command to import API (requires authentication)
# curl -k -H "Authorization: Bearer <access_token>" \
#      -H "Content-Type: application/json" \
#      -d @wso2-am/api-definitions/auth-api.json \
#      https://localhost:9443/api/am/publisher/v4/apis/import-openapi