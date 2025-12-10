#!/bin/bash
# Script para crear presupuestos y alarmas de costos en AWS

# Variables
BUDGET_NAME="MonthlyEC2Budget"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
EMAIL="tu-email@ejemplo.com"  # Reemplazar con tu email

echo "Configurando AWS Budget para la cuenta: $ACCOUNT_ID"
echo "Budget Name: $BUDGET_NAME"
echo ""

# Crear el presupuesto
echo "Creando presupuesto mensual de EC2..."
aws budgets create-budget \
  --account-id $ACCOUNT_ID \
  --budget file://budget-config.json \
  --notifications-with-subscribers file://budget-notifications.json

if [ $? -eq 0 ]; then
  echo "✓ Presupuesto creado exitosamente"
else
  echo "✗ Error al crear el presupuesto"
  exit 1
fi

# Crear presupuestos adicionales para otros servicios
echo ""
echo "Creando presupuesto global de AWS..."

# Presupuesto total mensual
aws budgets create-budget \
  --account-id $ACCOUNT_ID \
  --budget '{
    "BudgetName": "MonthlyTotalBudget",
    "BudgetLimit": {
      "Amount": "200",
      "Unit": "USD"
    },
    "TimeUnit": "MONTHLY",
    "BudgetType": "COST",
    "CostTypes": {
      "IncludeTax": true,
      "IncludeSubscription": true,
      "UseBlended": false
    }
  }' \
  --notifications-with-subscribers '[
    {
      "Notification": {
        "NotificationType": "ACTUAL",
        "ComparisonOperator": "GREATER_THAN",
        "Threshold": 80,
        "ThresholdType": "PERCENTAGE"
      },
      "Subscribers": [
        {
          "SubscriptionType": "EMAIL",
          "Address": "'$EMAIL'"
        }
      ]
    }
  ]'

echo ""
echo "✓ Todos los presupuestos han sido configurados"
echo ""
echo "Puedes verificarlos en:"
echo "https://console.aws.amazon.com/billing/home#/budgets"

