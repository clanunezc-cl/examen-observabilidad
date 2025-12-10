"""
Aplicación de ejemplo con métricas personalizadas para Prometheus
Simula un servicio de procesamiento de órdenes con instrumentación completa
"""

from flask import Flask, jsonify, request
from prometheus_client import Counter, Histogram, Gauge, generate_latest, REGISTRY
import time
import random

app = Flask(__name__)

# ========================================
# DEFINICIÓN DE MÉTRICAS PERSONALIZADAS
# ========================================

# Contador: Total de órdenes procesadas
orders_total = Counter(
    'orders_total',
    'Total de órdenes procesadas',
    ['status', 'payment_method']
)

# Contador: Total de errores
orders_errors_total = Counter(
    'orders_errors_total',
    'Total de errores al procesar órdenes',
    ['error_type']
)

# Histograma: Latencia de procesamiento de órdenes
orders_duration_seconds = Histogram(
    'orders_duration_seconds',
    'Tiempo de procesamiento de órdenes en segundos',
    ['endpoint'],
    buckets=[0.1, 0.25, 0.5, 0.75, 1.0, 2.5, 5.0, 10.0]
)

# Gauge: Órdenes en proceso actualmente
orders_in_progress = Gauge(
    'orders_in_progress',
    'Número de órdenes siendo procesadas actualmente'
)

# Gauge: Valor total de órdenes (en dinero)
orders_value_total = Gauge(
    'orders_value_total',
    'Valor total acumulado de órdenes en dólares'
)

# Contador: Solicitudes HTTP totales
http_requests_total = Counter(
    'http_requests_total',
    'Total de solicitudes HTTP',
    ['method', 'endpoint', 'status']
)

# Histograma: Tamaño de las órdenes
order_items_count = Histogram(
    'order_items_count',
    'Número de items por orden',
    buckets=[1, 2, 5, 10, 20, 50]
)


# ========================================
# SIMULADOR DE PROCESAMIENTO
# ========================================

def process_order(order_data):
    """Simula el procesamiento de una orden"""
    orders_in_progress.inc()
    
    try:
        # Simular tiempo de procesamiento variable
        processing_time = random.uniform(0.1, 2.0)
        time.sleep(processing_time)
        
        # Simular fallo aleatorio (10% de probabilidad)
        if random.random() < 0.1:
            orders_errors_total.labels(error_type='payment_failed').inc()
            raise Exception("Error de pago")
        
        # Procesar la orden exitosamente
        payment_method = order_data.get('payment_method', 'credit_card')
        items_count = len(order_data.get('items', []))
        total_value = sum(item.get('price', 0) for item in order_data.get('items', []))
        
        # Registrar métricas
        orders_total.labels(status='success', payment_method=payment_method).inc()
        order_items_count.observe(items_count)
        orders_value_total.inc(total_value)
        
        return {
            'status': 'success',
            'order_id': f"ORD-{random.randint(10000, 99999)}",
            'processing_time': processing_time,
            'total_value': total_value
        }
        
    except Exception as e:
        orders_total.labels(status='failed', payment_method='unknown').inc()
        raise
    
    finally:
        orders_in_progress.dec()


# ========================================
# ENDPOINTS DE LA API
# ========================================

@app.route('/')
def home():
    http_requests_total.labels(method='GET', endpoint='/', status='200').inc()
    return jsonify({
        'service': 'Orders Processing Service',
        'version': '1.0.0',
        'status': 'running',
        'endpoints': {
            '/metrics': 'Prometheus metrics endpoint',
            '/order': 'POST - Create new order',
            '/health': 'GET - Health check',
            '/stats': 'GET - Current statistics'
        }
    })


@app.route('/metrics')
def metrics():
    """Endpoint de métricas para Prometheus"""
    return generate_latest(REGISTRY)


@app.route('/health')
def health():
    http_requests_total.labels(method='GET', endpoint='/health', status='200').inc()
    return jsonify({'status': 'healthy', 'timestamp': time.time()})


@app.route('/order', methods=['POST'])
@orders_duration_seconds.labels(endpoint='/order').time()
def create_order():
    """Crear una nueva orden"""
    try:
        order_data = request.get_json() or {}
        
        # Validación básica
        if not order_data.get('items'):
            http_requests_total.labels(method='POST', endpoint='/order', status='400').inc()
            orders_errors_total.labels(error_type='validation_error').inc()
            return jsonify({'error': 'Items are required'}), 400
        
        # Procesar la orden
        result = process_order(order_data)
        http_requests_total.labels(method='POST', endpoint='/order', status='200').inc()
        
        return jsonify(result), 200
        
    except Exception as e:
        http_requests_total.labels(method='POST', endpoint='/order', status='500').inc()
        return jsonify({'error': str(e)}), 500


@app.route('/stats')
def stats():
    """Estadísticas actuales del servicio"""
    http_requests_total.labels(method='GET', endpoint='/stats', status='200').inc()
    
    return jsonify({
        'orders_in_progress': orders_in_progress._value._value,
        'total_value': orders_value_total._value._value,
        'timestamp': time.time()
    })


@app.route('/simulate', methods=['POST'])
def simulate_traffic():
    """Simular tráfico para pruebas (opcional)"""
    try:
        num_orders = int(request.args.get('count', 10))
        
        results = []
        for i in range(num_orders):
            # Generar orden aleatoria
            order = {
                'payment_method': random.choice(['credit_card', 'debit_card', 'paypal', 'cash']),
                'items': [
                    {'name': f'Item {j}', 'price': random.uniform(10, 100)}
                    for j in range(random.randint(1, 10))
                ]
            }
            
            try:
                result = process_order(order)
                results.append(result)
            except:
                pass
            
            # Pequeña pausa entre órdenes
            time.sleep(0.1)
        
        return jsonify({
            'simulated_orders': num_orders,
            'successful': len(results)
        })
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


# ========================================
# INICIALIZACIÓN
# ========================================

if __name__ == '__main__':
    print("=" * 60)
    print("Orders Processing Service con Métricas Prometheus")
    print("=" * 60)
    print("\nEndpoints disponibles:")
    print("  - http://localhost:8000/          (Info del servicio)")
    print("  - http://localhost:8000/metrics   (Métricas Prometheus)")
    print("  - http://localhost:8000/health    (Health check)")
    print("  - http://localhost:8000/order     (POST - Crear orden)")
    print("  - http://localhost:8000/stats     (Estadísticas)")
    print("  - http://localhost:8000/simulate  (POST - Simular tráfico)")
    print("\nIniciando servidor en puerto 8000...")
    print("=" * 60)
    
    app.run(host='0.0.0.0', port=8000, debug=False)

