# Guía de Monitoreo y Optimización de Costos AWS

## Descripción General

Esta sección cubre la implementación de monitoreo de costos y optimización financiera (FinOps) en AWS, utilizando AWS Budgets, Cost Explorer y CloudWatch para controlar y optimizar el gasto.

## ¿Qué es FinOps?

**FinOps (Financial Operations)** es una práctica cultural y operacional que une tecnología, finanzas y negocio para optimizar el valor de la nube. Los principios clave son:

1. **Visibilidad**: Conocer exactamente dónde y cómo se gasta
2. **Optimización**: Reducir costos sin sacrificar rendimiento
3. **Gobernanza**: Establecer políticas y límites de gasto
4. **Cultura**: Responsabilidad compartida sobre los costos

## Componentes de la Solución

### 1. AWS Budgets

Presupuestos configurados para alertar sobre gastos excesivos:

- **MonthlyEC2Budget**: $100/mes para servicios EC2
- **MonthlyTotalBudget**: $200/mes para todos los servicios

#### Alarmas Configuradas

| Tipo | Umbral | Descripción |
|------|--------|-------------|
| ACTUAL | 80% | Alerta cuando el gasto alcanza el 80% del presupuesto |
| ACTUAL | 100% | Alerta cuando se supera el presupuesto |
| FORECASTED | 100% | Alerta cuando se proyecta superar el presupuesto |

### 2. Cost Explorer

Herramienta de AWS para análisis detallado de costos:

- Análisis por servicio
- Análisis por región
- Análisis por etiquetas (tags)
- Tendencias y proyecciones

### 3. CloudWatch Billing Metrics

Métricas automáticas de facturación en CloudWatch:

- `EstimatedCharges` - Cargo estimado actual
- Alertas proactivas basadas en umbrales

## Configuración Paso a Paso

### Paso 1: Habilitar Billing Alerts

```bash
# Habilitar billing metrics en CloudWatch
aws ce put-cost-allocation-tag \
  --tag-keys Environment Project Owner

# Habilitar recepción de billing alerts
aws cloudwatch put-metric-alarm \
  --alarm-name "BillingAlarm" \
  --alarm-description "Alerta cuando el cargo estimado supera $100" \
  --metric-name EstimatedCharges \
  --namespace AWS/Billing \
  --statistic Maximum \
  --period 21600 \
  --evaluation-periods 1 \
  --threshold 100.0 \
  --comparison-operator GreaterThanThreshold \
  --dimensions Name=Currency,Value=USD
```

### Paso 2: Crear Presupuestos

```bash
# Editar budget-config.json con tus valores
nano budget-config.json

# Ejecutar el script de creación
chmod +x create-budget.sh
./create-budget.sh
```

### Paso 3: Configurar Tags para Cost Allocation

```bash
# Etiquetar recursos EC2 para seguimiento de costos
aws ec2 create-tags \
  --resources i-1234567890abcdef0 \
  --tags Key=Environment,Value=Production \
         Key=Project,Value=Monitoring \
         Key=Owner,Value=DevOps-Team \
         Key=CostCenter,Value=Engineering
```

## Estrategias de Optimización de Costos

### 1. Right-Sizing de Instancias

**Problema**: Instancias sobredimensionadas que no utilizan sus recursos

**Solución**:
```bash
# Analizar utilización de instancias
aws ce get-rightsizing-recommendation \
  --service AmazonEC2 \
  --region us-east-1
```

**Recomendaciones**:
- Monitorear CPU, memoria y red durante 2 semanas
- Si CPU < 40% constantemente → considerar instancia más pequeña
- Usar Compute Optimizer para recomendaciones automáticas

### 2. Uso de Reserved Instances y Savings Plans

**Beneficios**: Hasta 72% de descuento vs On-Demand

**Cuándo usar**:
- Cargas de trabajo predecibles y constantes
- Compromisos de 1 o 3 años
- Instancias que corren 24/7

```bash
# Ver recomendaciones de Reserved Instances
aws ce get-reservation-purchase-recommendation \
  --service AmazonEC2 \
  --lookback-period-in-days SIXTY_DAYS \
  --term-in-years ONE_YEAR \
  --payment-option NO_UPFRONT
```

### 3. Automatización con Scheduling

**Concepto**: Apagar recursos en horarios no productivos

**Implementación**:
```bash
# Lambda function para detener instancias por las noches
# EventBridge rule: cron(0 22 * * ? *)  # 10 PM diario

# Ejemplo de script de parada
aws ec2 stop-instances \
  --instance-ids $(aws ec2 describe-instances \
    --filters "Name=tag:AutoStop,Values=true" \
    --query "Reservations[].Instances[].InstanceId" \
    --output text)
```

**Ahorro estimado**: 65% en instancias de desarrollo/QA

### 4. Optimización de Almacenamiento

```bash
# Identificar volúmenes EBS no utilizados
aws ec2 describe-volumes \
  --filters Name=status,Values=available \
  --query "Volumes[*].[VolumeId,Size,VolumeType]" \
  --output table

# Identificar snapshots antiguos (>90 días)
aws ec2 describe-snapshots \
  --owner-ids self \
  --query "Snapshots[?StartTime<='$(date -d '90 days ago' -I)'].[SnapshotId,StartTime,VolumeSize]" \
  --output table
```

### 5. Uso de Spot Instances

**Beneficios**: Hasta 90% de descuento vs On-Demand

**Cuándo usar**:
- Cargas de trabajo fault-tolerant
- Procesamiento batch
- CI/CD
- Análisis de datos

## Mejores Prácticas de FinOps

### 1. Etiquetado Consistente

```yaml
Tags obligatorios:
  - Environment: [Production, Staging, Development, QA]
  - Project: [nombre-proyecto]
  - Owner: [equipo-responsable]
  - CostCenter: [centro-costos]
  - Application: [nombre-aplicacion]
  - AutoStop: [true/false]
```

### 2. Revisiones Periódicas

- **Diarias**: Revisar alertas de presupuesto
- **Semanales**: Analizar tendencias en Cost Explorer
- **Mensuales**: Revisión completa de costos con stakeholders
- **Trimestrales**: Evaluar Reserved Instances y Savings Plans

### 3. Cultura de Costos

**Implementar**:
- Dashboards de costos visibles para todos los equipos
- Métricas de eficiencia (costo por transacción, por usuario)
- Incentivos por optimización de costos
- Training en mejores prácticas de costos

### 4. Automatización

```bash
# Ejemplo: Lambda para reportes automáticos de costos
# Envía reporte semanal por email con:
# - Gasto actual vs presupuesto
# - Top 5 servicios más costosos
# - Recursos sin etiquetar
# - Recomendaciones de optimización
```

## Métricas Clave de FinOps

### 1. Unit Economics

```
Costo por usuario activo = Costo total / Usuarios activos mensuales
Costo por transacción = Costo total / Número de transacciones
Costo por request = Costo de infraestructura / Total de requests
```

### 2. Eficiencia de Recursos

```
Utilización de CPU = CPU promedio utilizada / CPU total asignada
Utilización de memoria = Memoria promedia / Memoria total
Cobertura de RI = Horas cubiertas por RI / Total horas On-Demand
```

### 3. Waste (Desperdicio)

```
Recursos no utilizados:
- Instancias detenidas pero no terminadas
- Volúmenes EBS desconectados
- Elastic IPs no asociados
- Load Balancers sin targets
- Snapshots antiguos
```

## Integración con Observabilidad

### Correlación Costos-Rendimiento

```promql
# Costo por request en Grafana
sum(aws_billing_estimated_charges{service="AmazonEC2"}) 
/ 
sum(rate(http_requests_total[1h]))

# Latencia vs Costo
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))
vs
avg_over_time(aws_billing_estimated_charges[24h])
```

### Dashboard Unificado

Combinar en Grafana:
1. Métricas de rendimiento (Prometheus)
2. Métricas de infraestructura (CloudWatch)
3. Métricas de costos (AWS Billing)
4. Métricas de negocio (custom)

## Alertas de Costos Recomendadas

### CloudWatch Alarms

```bash
# 1. Costo diario inusual
aws cloudwatch put-metric-alarm \
  --alarm-name "DailyCostAnomaly" \
  --alarm-description "Detecta picos anormales en costos diarios" \
  --metric-name EstimatedCharges \
  --namespace AWS/Billing \
  --statistic Maximum \
  --period 86400 \
  --evaluation-periods 1 \
  --threshold 10.0 \
  --comparison-operator GreaterThanThreshold

# 2. Servicio específico (EC2)
aws cloudwatch put-metric-alarm \
  --alarm-name "EC2-CostAlert" \
  --metric-name EstimatedCharges \
  --namespace AWS/Billing \
  --statistic Maximum \
  --dimensions Name=ServiceName,Value=AmazonEC2 Name=Currency,Value=USD \
  --period 21600 \
  --threshold 50.0 \
  --comparison-operator GreaterThanThreshold
```

## Herramientas Adicionales

### 1. AWS Cost Anomaly Detection

```bash
# Habilitar detección de anomalías
aws ce create-anomaly-monitor \
  --anomaly-monitor '{
    "MonitorName": "EC2-AnomalyMonitor",
    "MonitorType": "DIMENSIONAL",
    "MonitorDimension": "SERVICE"
  }'
```

### 2. AWS Compute Optimizer

```bash
# Obtener recomendaciones de optimización
aws compute-optimizer get-ec2-instance-recommendations \
  --instance-arns arn:aws:ec2:us-east-1:123456789012:instance/i-1234567890abcdef0
```

### 3. Trusted Advisor

Revisar recomendaciones en:
- Cost Optimization
- Performance
- Security
- Fault Tolerance
- Service Limits

## Reportes y Dashboards

### Reporte Mensual Recomendado

```markdown
# Reporte de Costos - [Mes/Año]

## Resumen Ejecutivo
- Gasto total: $XXX
- vs Presupuesto: XX%
- vs Mes anterior: +/- XX%

## Desglose por Servicio
1. EC2: $XX (XX%)
2. RDS: $XX (XX%)
3. S3: $XX (XX%)

## Top 5 Recursos Más Costosos
[Lista con costos]

## Optimizaciones Realizadas
[Acciones tomadas y ahorros]

## Recomendaciones
[Próximas optimizaciones]
```

## Comandos Útiles

```bash
# Ver costo actual del mes
aws ce get-cost-and-usage \
  --time-period Start=$(date +%Y-%m-01),End=$(date +%Y-%m-%d) \
  --granularity DAILY \
  --metrics BlendedCost \
  --group-by Type=DIMENSION,Key=SERVICE

# Proyección de fin de mes
aws ce get-cost-forecast \
  --time-period Start=$(date +%Y-%m-%d),End=$(date -d "$(date +%Y-%m-01) +1 month -1 day" +%Y-%m-%d) \
  --metric BLENDED_COST \
  --granularity MONTHLY

# Listar presupuestos
aws budgets describe-budgets \
  --account-id $(aws sts get-caller-identity --query Account --output text)
```

## ROI de la Observabilidad de Costos

### Beneficios Cuantificables

1. **Reducción de costos**: 15-30% promedio
2. **Prevención de sobrecostos**: Alertas tempranas evitan facturas inesperadas
3. **Mejor planificación**: Proyecciones precisas para presupuestos
4. **Optimización continua**: Identificación de ineficiencias

### Tiempo de Implementación vs Ahorro

```
Inversión inicial: 8-16 horas de configuración
Ahorro mensual estimado: $500-$2000 (dependiendo del gasto base)
ROI: 100-300% en el primer año
```

## Checklist de Implementación

- [ ] Habilitar billing alerts en CloudWatch
- [ ] Crear presupuestos mensuales con AWS Budgets
- [ ] Configurar alarmas de costos (80%, 100%)
- [ ] Implementar etiquetado consistente de recursos
- [ ] Configurar Cost Allocation Tags
- [ ] Habilitar Cost Anomaly Detection
- [ ] Crear dashboard de costos en Grafana/CloudWatch
- [ ] Configurar reportes automáticos semanales
- [ ] Documentar proceso de revisión de costos
- [ ] Entrenar al equipo en mejores prácticas de FinOps

## Conclusión

El monitoreo de costos es una parte fundamental de la observabilidad moderna. No basta con saber que tu sistema funciona; también debes saber cuánto te cuesta que funcione. La implementación de estas prácticas de FinOps te permitirá:

- **Visibilidad completa** de dónde se gasta el presupuesto
- **Control proactivo** mediante alertas y presupuestos
- **Optimización continua** identificando ineficiencias
- **Justificación de inversiones** en infraestructura basada en datos

La observabilidad de costos no es un proyecto único, sino un proceso continuo de medición, análisis y optimización que debe integrarse en la cultura del equipo.

