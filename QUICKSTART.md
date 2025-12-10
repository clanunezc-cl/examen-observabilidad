# Guía Rápida de Inicio

Esta guía te llevará a tener el sistema funcionando en 30 minutos.

## Pre-requisitos

- ✅ Instancia EC2 ejecutándose
- ✅ SSH acceso a la instancia
- ✅ Cuenta de Grafana Cloud (gratuita)
- ✅ AWS CLI configurado

## Instalación en 5 Pasos

### 1. Clonar el Repositorio (2 min)

```bash
ssh -i tu-key.pem ec2-user@tu-instancia.amazonaws.com
git clone https://github.com/tu-usuario/examen-observabilidad.git
cd examen-observabilidad
```

### 2. Ejecutar Instalación Automática (5 min)

```bash
chmod +x install.sh
./install.sh
```

Esto instalará:
- Node Exporter
- Aplicación con métricas personalizadas
- Dependencias necesarias

### 3. Configurar Grafana Cloud (10 min)

1. Registrarse en https://grafana.com (plan gratuito)
2. Crear stack de Grafana Cloud
3. Obtener credenciales de Prometheus:
   - Remote Write Endpoint
   - Instance ID
   - API Key
4. Editar `prometheus/prometheus.yml`:
   ```bash
   nano prometheus/prometheus.yml
   # Actualizar sección remote_write con tus credenciales
   ```

### 4. Instalar Prometheus (5 min)

```bash
# Descargar
wget https://github.com/prometheus/prometheus/releases/download/v2.45.0/prometheus-2.45.0.linux-amd64.tar.gz
tar xvfz prometheus-2.45.0.linux-amd64.tar.gz

# Instalar
sudo mv prometheus-2.45.0.linux-amd64/prometheus /usr/local/bin/
sudo cp prometheus/prometheus.yml /etc/prometheus/

# Ejecutar
prometheus --config.file=/etc/prometheus/prometheus.yml
```

### 5. Verificar (3 min)

```bash
# Verificar métricas locales
curl http://localhost:9100/metrics  # Node Exporter
curl http://localhost:8000/metrics  # App

# Verificar en Grafana Cloud
# Ir a Explore → Ejecutar: up{job="node_exporter"}
```

## Configuración de CloudWatch (5 min)

```bash
cd cloudwatch

# Crear dashboard
./create-dashboard.sh

# Configurar alarmas
# Editar con tu Instance ID
nano create-alarms.sh
./create-alarms.sh
```

## Configurar Presupuestos (3 min)

```bash
cd costos

# Editar con tu email
nano budget-config.json
./create-budget.sh
```

## ✅ Verificación Final

- [ ] Node Exporter ejecutándose
- [ ] Aplicación ejecutándose
- [ ] Métricas visibles en Grafana Cloud
- [ ] Dashboard de CloudWatch creado
- [ ] Alarmas de CloudWatch activas
- [ ] Presupuesto de AWS configurado

## 🎉 ¡Listo!

Tu sistema de observabilidad está funcionando. Ahora puedes:

1. Crear dashboards en Grafana
2. Configurar alertas
3. Generar tráfico de prueba: `curl -X POST http://localhost:8000/simulate?count=100`

## Problemas Comunes

**No aparecen métricas en Grafana**
- Verificar credenciales en prometheus.yml
- Verificar que Prometheus esté enviando: `curl http://localhost:9090/metrics`

**Servicios no inician**
- Ver logs: `sudo journalctl -u node_exporter -f`
- Verificar puertos: `sudo netstat -tulpn | grep -E "9100|8000"`

**CloudWatch no muestra datos**
- Esperar 5-10 minutos
- Verificar región correcta
- Verificar permisos IAM

Para ayuda detallada, ver README.md completo.

