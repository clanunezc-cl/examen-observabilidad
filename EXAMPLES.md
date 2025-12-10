# Ejemplos de Uso de la API de Métricas

Este archivo contiene ejemplos prácticos para interactuar con la aplicación y generar métricas.

## Información del Servicio

```bash
curl http://localhost:8000/
```

**Respuesta**:
```json
{
  "service": "Orders Processing Service",
  "version": "1.0.0",
  "status": "running",
  "endpoints": {
    "/metrics": "Prometheus metrics endpoint",
    "/order": "POST - Create new order",
    "/health": "GET - Health check",
    "/stats": "GET - Current statistics"
  }
}
```

## Ver Métricas de Prometheus

```bash
curl http://localhost:8000/metrics
```

## Health Check

```bash
curl http://localhost:8000/health
```

## Crear Órdenes Individuales

### Orden Simple

```bash
curl -X POST http://localhost:8000/order \
  -H "Content-Type: application/json" \
  -d '{
    "payment_method": "credit_card",
    "items": [
      {"name": "Laptop", "price": 999.99}
    ]
  }'
```

### Orden con Múltiples Items

```bash
curl -X POST http://localhost:8000/order \
  -H "Content-Type: application/json" \
  -d '{
    "payment_method": "paypal",
    "items": [
      {"name": "Mouse", "price": 29.99},
      {"name": "Keyboard", "price": 79.99},
      {"name": "Monitor", "price": 299.99}
    ]
  }'
```

### Diferentes Métodos de Pago

```bash
# Tarjeta de débito
curl -X POST http://localhost:8000/order \
  -H "Content-Type: application/json" \
  -d '{"payment_method": "debit_card", "items": [{"name": "Item", "price": 50}]}'

# Efectivo
curl -X POST http://localhost:8000/order \
  -H "Content-Type: application/json" \
  -d '{"payment_method": "cash", "items": [{"name": "Item", "price": 25}]}'
```

## Simular Tráfico

### Simular 10 órdenes

```bash
curl -X POST "http://localhost:8000/simulate?count=10"
```

### Simular 100 órdenes

```bash
curl -X POST "http://localhost:8000/simulate?count=100"
```

### Simular carga continua (en background)

```bash
# Generar 50 órdenes cada 30 segundos durante 5 minutos
for i in {1..10}; do
  curl -X POST "http://localhost:8000/simulate?count=50"
  echo "Batch $i completado"
  sleep 30
done
```

## Ver Estadísticas Actuales

```bash
curl http://localhost:8000/stats
```

## Scripts de Prueba

### Script Bash: Carga Constante

```bash
#!/bin/bash
# Genera tráfico constante durante 1 hora

END_TIME=$((SECONDS + 3600))

while [ $SECONDS -lt $END_TIME ]; do
    # Generar orden aleatoria
    PRICE=$((RANDOM % 100 + 10))
    PAYMENT=$(shuf -n1 -e "credit_card" "debit_card" "paypal" "cash")
    
    curl -s -X POST http://localhost:8000/order \
      -H "Content-Type: application/json" \
      -d "{\"payment_method\": \"$PAYMENT\", \"items\": [{\"name\": \"Item\", \"price\": $PRICE}]}" \
      > /dev/null
    
    echo "Orden creada: $PAYMENT - \$$PRICE"
    sleep 2
done
```

### Script Python: Generador de Carga

```python
import requests
import time
import random

URL = "http://localhost:8000/order"

payment_methods = ["credit_card", "debit_card", "paypal", "cash"]
items_catalog = [
    {"name": "Laptop", "price": 999.99},
    {"name": "Mouse", "price": 29.99},
    {"name": "Keyboard", "price": 79.99},
    {"name": "Monitor", "price": 299.99},
    {"name": "Headphones", "price": 149.99},
]

def generate_order():
    payment = random.choice(payment_methods)
    num_items = random.randint(1, 3)
    items = random.sample(items_catalog, num_items)
    
    return {
        "payment_method": payment,
        "items": items
    }

# Generar 100 órdenes
for i in range(100):
    order = generate_order()
    response = requests.post(URL, json=order)
    print(f"Orden {i+1}: {response.status_code}")
    time.sleep(0.5)
```

## Consultas PromQL Útiles

Una vez que las métricas estén en Prometheus/Grafana:

```promql
# Tasa de órdenes por segundo
rate(orders_total[5m])

# Tasa de órdenes por minuto
rate(orders_total[1m]) * 60

# Distribución por método de pago
sum by (payment_method) (orders_total)

# Tasa de error
sum(rate(orders_errors_total[5m])) / sum(rate(orders_total[5m]))

# Latencia P95
histogram_quantile(0.95, rate(orders_duration_seconds_bucket[5m]))

# Top 3 métodos de pago más usados
topk(3, sum by (payment_method) (rate(orders_total[1h])))
```

## Validación de Métricas

### Verificar que las métricas están expuestas

```bash
# Ver todas las métricas
curl http://localhost:8000/metrics | grep orders_

# Contar tipos de métricas
curl -s http://localhost:8000/metrics | grep "# TYPE orders_" | wc -l

# Ver valores actuales
curl -s http://localhost:8000/metrics | grep "orders_total"
```

### Ejemplo de respuesta esperada

```
# HELP orders_total Total de órdenes procesadas
# TYPE orders_total counter
orders_total{payment_method="credit_card",status="success"} 45.0
orders_total{payment_method="paypal",status="success"} 23.0
orders_total{payment_method="debit_card",status="success"} 18.0
orders_total{payment_method="cash",status="success"} 12.0
orders_total{payment_method="unknown",status="failed"} 5.0

# HELP orders_errors_total Total de errores al procesar órdenes
# TYPE orders_errors_total counter
orders_errors_total{error_type="payment_failed"} 5.0

# HELP orders_in_progress Número de órdenes siendo procesadas actualmente
# TYPE orders_in_progress gauge
orders_in_progress 2.0

# HELP orders_value_total Valor total acumulado de órdenes en dólares
# TYPE orders_value_total gauge
orders_value_total 8456.78
```

## Troubleshooting

### Aplicación no responde

```bash
# Verificar que está ejecutándose
sudo systemctl status orders-app

# Ver logs
sudo journalctl -u orders-app -f

# Reiniciar
sudo systemctl restart orders-app
```

### Puerto ocupado

```bash
# Ver qué proceso usa el puerto 8000
sudo netstat -tulpn | grep 8000

# O usar lsof
sudo lsof -i :8000
```

### Errores de conexión

```bash
# Verificar firewall
sudo iptables -L -n | grep 8000

# En EC2, verificar Security Group permite puerto 8000
```

