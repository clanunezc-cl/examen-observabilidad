# Guía de Configuración de AWS CloudWatch

## Descripción General

Este directorio contiene las configuraciones para monitoreo de EC2 usando AWS CloudWatch, incluyendo dashboards y alarmas.

## Contenido

- `cloudwatch-dashboard.json` - Definición del dashboard de CloudWatch
- `alarm-high-cpu.json` - Alarma para CPU alta
- `alarm-status-check.json` - Alarma para status checks fallidos
- `alarm-high-network.json` - Alarma para tráfico de red alto
- `create-dashboard.sh` - Script para crear el dashboard
- `create-alarms.sh` - Script para crear las alarmas

## Dashboard de CloudWatch

El dashboard incluye los siguientes paneles:

### 1. Métricas Principales
- **CPU Utilization**: Gráfico de líneas con promedio y máximo
- **Network Traffic**: Tráfico de red entrante y saliente
- **Disk Operations**: Operaciones de lectura y escritura de disco
- **Status Checks**: Estado de health checks del sistema

### 2. Valores Actuales (Single Value)
- CPU actual
- Network In total
- Network Out total
- Status checks fallidos

### 3. Logs
- Vista de logs recientes de EC2

## Configuración Paso a Paso

### Prerrequisitos

1. AWS CLI instalado y configurado
2. Credenciales con permisos de CloudWatch
3. Una instancia EC2 en ejecución
4. Un topic de SNS para notificaciones

### Paso 1: Configurar SNS Topic

```bash
# Crear topic SNS para notificaciones
aws sns create-topic --name EC2-Monitoring-Alerts

# Suscribirse al topic con email
aws sns subscribe \
  --topic-arn arn:aws:sns:us-east-1:123456789012:EC2-Monitoring-Alerts \
  --protocol email \
  --notification-endpoint tu-email@ejemplo.com

# Confirmar la suscripción desde el email recibido
```

### Paso 2: Crear Dashboard

```bash
# Opción 1: Usando el script
cd cloudwatch
chmod +x create-dashboard.sh
./create-dashboard.sh

# Opción 2: Usando AWS CLI directamente
aws cloudwatch put-dashboard \
  --dashboard-name EC2-Monitoring-Dashboard \
  --dashboard-body file://cloudwatch-dashboard.json \
  --region us-east-1
```

### Paso 3: Configurar Alarmas

```bash
# Editar create-alarms.sh con tu Instance ID y SNS Topic ARN
nano create-alarms.sh

# Ejecutar el script
chmod +x create-alarms.sh
./create-alarms.sh
```

### Paso 4: Verificar desde la Consola

1. Acceder a [CloudWatch Console](https://console.aws.amazon.com/cloudwatch/)
2. Ir a **Dashboards** para ver el dashboard creado
3. Ir a **Alarms** para verificar las alarmas

## Métricas Monitoreadas

### Métricas de EC2 Estándar

| Métrica | Descripción | Unidad | Periodo |
|---------|-------------|--------|---------|
| CPUUtilization | Porcentaje de CPU utilizado | Percent | 5 min |
| NetworkIn | Bytes recibidos | Bytes | 5 min |
| NetworkOut | Bytes enviados | Bytes | 5 min |
| DiskReadBytes | Bytes leídos del disco | Bytes | 5 min |
| DiskWriteBytes | Bytes escritos al disco | Bytes | 5 min |
| StatusCheckFailed | Checks de estado fallidos | Count | 1 min |

## Alarmas Configuradas

### 1. High CPU Utilization
- **Condición**: CPU promedio > 80% durante 5 minutos
- **Acción**: Notificación SNS
- **Severidad**: Alta

### 2. Status Check Failed
- **Condición**: Cualquier status check falla durante 2 periodos consecutivos
- **Acción**: Notificación SNS + Auto-recovery de EC2
- **Severidad**: Crítica

### 3. High Network Traffic
- **Condición**: Tráfico saliente > 1GB en 5 minutos
- **Acción**: Notificación SNS
- **Severidad**: Media

## Comandos Útiles

### Ver métricas en tiempo real

```bash
# CPU Utilization
aws cloudwatch get-metric-statistics \
  --namespace AWS/EC2 \
  --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value=i-1234567890abcdef0 \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Average \
  --region us-east-1
```

### Listar alarmas

```bash
# Todas las alarmas
aws cloudwatch describe-alarms --region us-east-1

# Alarmas específicas de una instancia
aws cloudwatch describe-alarms \
  --alarm-name-prefix "EC2-" \
  --region us-east-1
```

### Probar alarma

```bash
# Cambiar estado de alarma manualmente para probar
aws cloudwatch set-alarm-state \
  --alarm-name "EC2-High-CPU-Utilization-i-1234567890abcdef0" \
  --state-value ALARM \
  --state-reason "Testing alarm" \
  --region us-east-1
```

## Integración con Grafana

También puedes visualizar métricas de CloudWatch en Grafana:

1. Instalar el plugin de CloudWatch en Grafana
2. Configurar las credenciales de AWS
3. Crear dashboards combinando métricas de Prometheus y CloudWatch

## Costos

Las métricas básicas de EC2 son gratuitas. Ten en cuenta:

- Primeras 10 alarmas: Gratuitas
- Alarmas adicionales: $0.10/mes por alarma
- Métricas personalizadas: $0.30 por métrica/mes
- Dashboards: $3.00/mes por dashboard

## Mejores Prácticas

1. **Nombres descriptivos**: Usa nombres claros para alarmas y dashboards
2. **Umbrales apropiados**: Ajusta los umbrales según tu carga de trabajo
3. **Periodo de evaluación**: Balance entre sensibilidad y falsos positivos
4. **Acciones automáticas**: Usa auto-recovery para instancias críticas
5. **Documentación**: Documenta el propósito de cada alarma
6. **Revisión regular**: Revisa y ajusta alarmas periódicamente

## Troubleshooting

### No aparecen métricas
- Verificar que la instancia esté en ejecución
- Verificar permisos de CloudWatch
- Esperar 5-10 minutos para que aparezcan las métricas

### Alarmas no se disparan
- Verificar el SNS topic está configurado correctamente
- Verificar la suscripción está confirmada
- Revisar los logs de CloudWatch

### Dashboard vacío
- Verificar que el JSON esté correctamente formateado
- Verificar que el Instance ID exista en las dimensiones
- Verificar la región configurada

## Referencias

- [CloudWatch Metrics for EC2](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/viewing_metrics_with_cloudwatch.html)
- [CloudWatch Alarms](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/AlarmThatSendsEmail.html)
- [CloudWatch Dashboards](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch_Dashboards.html)

