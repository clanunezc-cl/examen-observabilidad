/**
 * Aplicación Node.js alternativa con métricas personalizadas para Prometheus
 * Simula un servicio de procesamiento de órdenes
 */

const express = require('express');
const promClient = require('prom-client');

const app = express();
app.use(express.json());

// ========================================
// CONFIGURACIÓN DE PROMETHEUS
// ========================================

// Registro de métricas
const register = new promClient.Registry();

// Habilitar métricas por defecto
promClient.collectDefaultMetrics({ register });

// ========================================
// DEFINICIÓN DE MÉTRICAS PERSONALIZADAS
// ========================================

// Contador: Total de órdenes procesadas
const ordersTotal = new promClient.Counter({
  name: 'orders_total',
  help: 'Total de órdenes procesadas',
  labelNames: ['status', 'payment_method'],
  registers: [register]
});

// Contador: Total de errores
const ordersErrorsTotal = new promClient.Counter({
  name: 'orders_errors_total',
  help: 'Total de errores al procesar órdenes',
  labelNames: ['error_type'],
  registers: [register]
});

// Histograma: Latencia de procesamiento
const ordersDuration = new promClient.Histogram({
  name: 'orders_duration_seconds',
  help: 'Tiempo de procesamiento de órdenes en segundos',
  labelNames: ['endpoint'],
  buckets: [0.1, 0.25, 0.5, 0.75, 1.0, 2.5, 5.0, 10.0],
  registers: [register]
});

// Gauge: Órdenes en proceso
const ordersInProgress = new promClient.Gauge({
  name: 'orders_in_progress',
  help: 'Número de órdenes siendo procesadas actualmente',
  registers: [register]
});

// Gauge: Valor total de órdenes
const ordersValueTotal = new promClient.Gauge({
  name: 'orders_value_total',
  help: 'Valor total acumulado de órdenes en dólares',
  registers: [register]
});

// Contador: Solicitudes HTTP
const httpRequestsTotal = new promClient.Counter({
  name: 'http_requests_total',
  help: 'Total de solicitudes HTTP',
  labelNames: ['method', 'endpoint', 'status'],
  registers: [register]
});

// ========================================
// SIMULADOR DE PROCESAMIENTO
// ========================================

async function processOrder(orderData) {
  ordersInProgress.inc();
  
  const startTime = Date.now();
  
  try {
    // Simular tiempo de procesamiento
    const processingTime = Math.random() * 2000 + 100;
    await new Promise(resolve => setTimeout(resolve, processingTime));
    
    // Simular fallo aleatorio (10%)
    if (Math.random() < 0.1) {
      ordersErrorsTotal.labels('payment_failed').inc();
      throw new Error('Error de pago');
    }
    
    // Procesar la orden
    const paymentMethod = orderData.payment_method || 'credit_card';
    const totalValue = orderData.items.reduce((sum, item) => sum + (item.price || 0), 0);
    
    ordersTotal.labels('success', paymentMethod).inc();
    ordersValueTotal.inc(totalValue);
    
    return {
      status: 'success',
      order_id: `ORD-${Math.floor(Math.random() * 90000) + 10000}`,
      processing_time: processingTime / 1000,
      total_value: totalValue
    };
    
  } catch (error) {
    ordersTotal.labels('failed', 'unknown').inc();
    throw error;
  } finally {
    ordersInProgress.dec();
    const duration = (Date.now() - startTime) / 1000;
    ordersDuration.labels('/order').observe(duration);
  }
}

// ========================================
// ENDPOINTS
// ========================================

app.get('/', (req, res) => {
  httpRequestsTotal.labels('GET', '/', '200').inc();
  
  res.json({
    service: 'Orders Processing Service',
    version: '1.0.0',
    status: 'running',
    endpoints: {
      '/metrics': 'Prometheus metrics endpoint',
      '/order': 'POST - Create new order',
      '/health': 'GET - Health check',
      '/stats': 'GET - Current statistics'
    }
  });
});

app.get('/metrics', async (req, res) => {
  res.set('Content-Type', register.contentType);
  res.end(await register.metrics());
});

app.get('/health', (req, res) => {
  httpRequestsTotal.labels('GET', '/health', '200').inc();
  res.json({ status: 'healthy', timestamp: Date.now() });
});

app.post('/order', async (req, res) => {
  try {
    const orderData = req.body;
    
    if (!orderData.items || orderData.items.length === 0) {
      httpRequestsTotal.labels('POST', '/order', '400').inc();
      ordersErrorsTotal.labels('validation_error').inc();
      return res.status(400).json({ error: 'Items are required' });
    }
    
    const result = await processOrder(orderData);
    httpRequestsTotal.labels('POST', '/order', '200').inc();
    
    res.json(result);
    
  } catch (error) {
    httpRequestsTotal.labels('POST', '/order', '500').inc();
    res.status(500).json({ error: error.message });
  }
});

app.get('/stats', (req, res) => {
  httpRequestsTotal.labels('GET', '/stats', '200').inc();
  
  res.json({
    timestamp: Date.now()
  });
});

// ========================================
// INICIALIZACIÓN
// ========================================

const PORT = process.env.PORT || 8000;

app.listen(PORT, () => {
  console.log('='.repeat(60));
  console.log('Orders Processing Service con Métricas Prometheus');
  console.log('='.repeat(60));
  console.log('\nEndpoints disponibles:');
  console.log(`  - http://localhost:${PORT}/          (Info del servicio)`);
  console.log(`  - http://localhost:${PORT}/metrics   (Métricas Prometheus)`);
  console.log(`  - http://localhost:${PORT}/health    (Health check)`);
  console.log(`  - http://localhost:${PORT}/order     (POST - Crear orden)`);
  console.log(`  - http://localhost:${PORT}/stats     (Estadísticas)`);
  console.log(`\nServidor iniciado en puerto ${PORT}...`);
  console.log('='.repeat(60));
});

