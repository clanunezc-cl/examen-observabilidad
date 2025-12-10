#!/bin/bash
# Script para crear alarmas de CloudWatch mediante AWS CLI

# Variables
INSTANCE_ID="i-1234567890abcdef0"  # Reemplazar con tu Instance ID
SNS_TOPIC_ARN="arn:aws:sns:us-east-1:123456789012:NotifyMe"  # Reemplazar con tu SNS Topic

echo "Configurando alarmas de CloudWatch para instancia: $INSTANCE_ID"

# 1. Alarma de CPU alta
echo "Creando alarma: High CPU Utilization..."
aws cloudwatch put-metric-alarm \
  --alarm-name "EC2-High-CPU-Utilization-$INSTANCE_ID" \
  --alarm-description "Alarma cuando CPU > 80% por 5 minutos" \
  --alarm-actions $SNS_TOPIC_ARN \
  --metric-name CPUUtilization \
  --namespace AWS/EC2 \
  --statistic Average \
  --period 300 \
  --evaluation-periods 1 \
  --threshold 80.0 \
  --comparison-operator GreaterThanThreshold \
  --dimensions Name=InstanceId,Value=$INSTANCE_ID \
  --treat-missing-data notBreaching \
  --region us-east-1

# 2. Alarma de Status Check
echo "Creando alarma: Status Check Failed..."
aws cloudwatch put-metric-alarm \
  --alarm-name "EC2-Status-Check-Failed-$INSTANCE_ID" \
  --alarm-description "Alarma cuando los status checks fallan" \
  --alarm-actions $SNS_TOPIC_ARN "arn:aws:automate:us-east-1:ec2:recover" \
  --metric-name StatusCheckFailed \
  --namespace AWS/EC2 \
  --statistic Maximum \
  --period 60 \
  --evaluation-periods 2 \
  --threshold 1.0 \
  --comparison-operator GreaterThanOrEqualToThreshold \
  --dimensions Name=InstanceId,Value=$INSTANCE_ID \
  --treat-missing-data breaching \
  --region us-east-1

# 3. Alarma de tráfico de red alto
echo "Creando alarma: High Network Traffic..."
aws cloudwatch put-metric-alarm \
  --alarm-name "EC2-High-Network-Traffic-$INSTANCE_ID" \
  --alarm-description "Alarma cuando tráfico saliente > 1GB en 5 minutos" \
  --alarm-actions $SNS_TOPIC_ARN \
  --metric-name NetworkOut \
  --namespace AWS/EC2 \
  --statistic Sum \
  --period 300 \
  --evaluation-periods 1 \
  --threshold 1073741824.0 \
  --comparison-operator GreaterThanThreshold \
  --dimensions Name=InstanceId,Value=$INSTANCE_ID \
  --treat-missing-data notBreaching \
  --region us-east-1

echo ""
echo "✓ Todas las alarmas han sido creadas exitosamente"
echo "Puedes verificarlas en: https://console.aws.amazon.com/cloudwatch/home?region=us-east-1#alarmsV2:"

