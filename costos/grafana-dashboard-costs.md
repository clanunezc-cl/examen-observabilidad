# Dashboard de Costos para Grafana

Este archivo contiene queries y configuraciones para visualizar métricas de costos de AWS en Grafana.

## Configuración del Data Source

### CloudWatch Data Source

```yaml
name: AWS-Billing
type: cloudwatch
jsonData:
  authType: keys  # o credentials/ec2_iam_role
  defaultRegion: us-east-1
  customMetricsNamespaces: AWS/Billing
```

## Queries para Dashboard de Costos

### 1. Costo Estimado Actual

```
Namespace: AWS/Billing
Metric: EstimatedCharges
Dimension: Currency=USD
Statistic: Maximum
Period: 6 hours
```

### 2. Costo por Servicio

```
Namespace: AWS/Billing
Metric: EstimatedCharges
Dimension: ServiceName=*
Statistic: Maximum
Period: 6 hours
```

### 3. Tendencia de Costos (Last 30 days)

```
Time Range: Last 30 days
Namespace: AWS/Billing
Metric: EstimatedCharges
Dimension: Currency=USD
Statistic: Maximum
Period: 1 day
```

## Integración con Cost Explorer API

Si quieres datos más detallados, puedes usar el plugin de AWS Cost Explorer para Grafana o crear un exporter custom.

### Custom Exporter Example (Python)

```python
import boto3
from prometheus_client import Gauge, start_http_server
from datetime import datetime, timedelta

# Métricas
aws_cost_today = Gauge('aws_cost_today', 'AWS cost today', ['service'])
aws_cost_month = Gauge('aws_cost_month', 'AWS cost this month', ['service'])

def collect_costs():
    ce = boto3.client('ce', region_name='us-east-1')
    
    # Costo de hoy
    today = datetime.now().date()
    response = ce.get_cost_and_usage(
        TimePeriod={
            'Start': str(today),
            'End': str(today + timedelta(days=1))
        },
        Granularity='DAILY',
        Metrics=['BlendedCost'],
        GroupBy=[{'Type': 'DIMENSION', 'Key': 'SERVICE'}]
    )
    
    for result in response['ResultsByTime'][0]['Groups']:
        service = result['Keys'][0]
        cost = float(result['Metrics']['BlendedCost']['Amount'])
        aws_cost_today.labels(service=service).set(cost)

if __name__ == '__main__':
    start_http_server(8001)
    while True:
        collect_costs()
        time.sleep(3600)  # Update every hour
```

## Alertas Recomendadas en Grafana

### Alerta 1: Costo Diario Alto

```
WHEN avg() OF query(A, 6h, now) IS ABOVE 10
```

### Alerta 2: Incremento Anormal

```
WHEN diff() OF query(A, 1d, now) IS ABOVE 20
```

## Panel Recommendations

1. **Gauge**: Costo actual vs presupuesto mensual
2. **Time Series**: Tendencia de costos últimos 30 días
3. **Pie Chart**: Distribución por servicio
4. **Stat Panel**: Proyección fin de mes
5. **Table**: Top 10 recursos más costosos

