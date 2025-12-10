# Guía de Uso de la Aplicación con Métricas Personalizadas

## Instalación y Ejecución

### Opción 1: Python (Flask)

```bash
# Instalar dependencias
pip install -r requirements.txt

# Ejecutar la aplicación
python main.py
```

### Opción 2: Node.js (Express)

```bash
# Instalar dependencias
npm install

# Ejecutar la aplicación
npm start
```

## Endpoints Disponibles

- **GET /** - Información del servicio
- **GET /metrics** - Endpoint de métricas para Prometheus
- **GET /health** - Health check
- **POST /order** - Crear una nueva orden
- **GET /stats** - Estadísticas actuales

## Ejemplo de Uso

### Crear una orden

```bash
curl -X POST http://localhost:8000/order \
  -H "Content-Type: application/json" \
  -d '{
    "payment_method": "credit_card",
    "items": [
      {"name": "Producto 1", "price": 29.99},
      {"name": "Producto 2", "price": 49.99}
    ]
  }'
```

### Ver métricas

```bash
curl http://localhost:8000/metrics
```

### Simular tráfico (solo Python)

```bash
curl -X POST "http://localhost:8000/simulate?count=50"
```

## Métricas Expuestas

1. **orders_total** - Total de órdenes procesadas (counter)
2. **orders_errors_total** - Total de errores (counter)
3. **orders_duration_seconds** - Latencia de procesamiento (histogram)
4. **orders_in_progress** - Órdenes en proceso (gauge)
5. **orders_value_total** - Valor total acumulado (gauge)
6. **http_requests_total** - Total de solicitudes HTTP (counter)

## Integración con Prometheus

Agregar en `prometheus.yml`:

```yaml
scrape_configs:
  - job_name: 'custom_app'
    static_configs:
      - targets: ['localhost:8000']
```

