#!/bin/bash
# Script para crear el dashboard de CloudWatch mediante AWS CLI

# Variables
DASHBOARD_NAME="EC2-Monitoring-Dashboard"
DASHBOARD_FILE="cloudwatch-dashboard.json"

echo "Creando dashboard de CloudWatch: $DASHBOARD_NAME"

# Crear dashboard
aws cloudwatch put-dashboard \
  --dashboard-name $DASHBOARD_NAME \
  --dashboard-body file://$DASHBOARD_FILE \
  --region us-east-1

if [ $? -eq 0 ]; then
  echo "✓ Dashboard creado exitosamente"
  echo "URL: https://console.aws.amazon.com/cloudwatch/home?region=us-east-1#dashboards:name=$DASHBOARD_NAME"
else
  echo "✗ Error al crear el dashboard"
  exit 1
fi

