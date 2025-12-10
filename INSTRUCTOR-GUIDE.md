# 📘 GUÍA DEL INSTRUCTOR - Solución del Examen

## Resumen para Presentación a los Alumnos

Este documento explica cómo presentar la solución del examen a los estudiantes.

---

## 🎯 Objetivos de Aprendizaje

Al completar este examen, los estudiantes aprenderán a:

1. **Implementar observabilidad end-to-end** en un entorno cloud real
2. **Integrar múltiples herramientas** de monitoreo (Prometheus, Grafana, CloudWatch)
3. **Crear métricas personalizadas** instrumentando aplicaciones
4. **Configurar alertas proactivas** para detección de problemas
5. **Aplicar prácticas FinOps** para control de costos

---

## 📊 Estructura de la Solución

### Componentes Principales

```
1. INFRAESTRUCTURA (EC2)
   └── Node Exporter → métricas del sistema

2. APLICACIÓN CUSTOM
   └── Flask/Express + Prometheus Client → métricas de negocio

3. RECOLECCIÓN
   └── Prometheus Agent → scraping y remote_write

4. ALMACENAMIENTO
   └── Prometheus Cloud (Grafana) → TSDB

5. VISUALIZACIÓN
   ├── Grafana Cloud → dashboards unificados
   └── CloudWatch → dashboards nativos AWS

6. ALERTAS
   ├── Grafana Alerts → notificaciones
   └── CloudWatch Alarms → SNS

7. FINOPS
   └── AWS Budgets → control de costos
```

---

## 🗣️ Puntos Clave para Explicar

### 1. ¿Por qué Múltiples Herramientas?

**Pregunta de estudiantes**: "¿Por qué usar tanto Prometheus como CloudWatch?"

**Respuesta**:
- **Prometheus/Grafana**: 
  - ✅ Métricas personalizadas flexibles
  - ✅ PromQL poderoso para queries complejas
  - ✅ Visualizaciones avanzadas
  - ✅ Open source, portátil entre clouds
  
- **CloudWatch**: 
  - ✅ Integrado nativamente con AWS
  - ✅ Métricas de servicios AWS sin configuración
  - ✅ Auto-recovery de instancias
  - ✅ Billing metrics

**Conclusión**: Ambos se complementan. En producción real, es común usar ambos.

### 2. ¿Por qué Métricas Personalizadas?

**Pregunta**: "¿No basta con métricas de infraestructura?"

**Respuesta**:
- Métricas de sistema (CPU, RAM) solo dicen "qué" está pasando
- Métricas de negocio dicen "por qué" y el impacto real
- Ejemplo:
  ```
  CPU al 90% → ¿Es malo? Depende.
  + 1000 órdenes/min procesándose → Es bueno (alta demanda)
  + 10 órdenes/min procesándose → Es malo (problema de rendimiento)
  ```

### 3. ¿Por qué FinOps?

**Pregunta**: "¿No se puede simplemente pagar lo que cueste?"

**Respuesta**:
- En empresas reales, el gasto cloud es uno de los costos más grandes
- Sin control, los costos crecen exponencialmente
- Ejemplo real:
  ```
  Startup pequeña: $5K/mes → $50K/mes en 6 meses
  Sin darse cuenta de instancias idle, snapshots antiguos, etc.
  Con FinOps: Reducción de 30-40% en costos
  ```

---

## 📝 Sugerencias de Presentación

### Orden Recomendado

1. **Demo en Vivo (20 min)**
   - Mostrar dashboards funcionando en Grafana
   - Generar órdenes y ver métricas en tiempo real
   - Disparar una alerta intencionalmente (simular CPU alta)
   - Mostrar CloudWatch dashboard
   - Mostrar presupuesto configurado

2. **Explicación Arquitectura (15 min)**
   - Dibujar flujo de datos en pizarra
   - Explicar cada componente y su rol
   - Enfatizar integración entre herramientas

3. **Walkthrough del Código (15 min)**
   - Mostrar `main.py` o `index.js`
   - Explicar instrumentación de métricas
   - Mostrar cómo crear Counter, Gauge, Histogram
   - Mostrar `prometheus.yml` y configuración

4. **Configuración CloudWatch (10 min)**
   - Mostrar JSONs de dashboard y alarmas
   - Explicar scripts de automatización
   - Demo de cómo crear desde CLI

5. **FinOps y Conclusiones (10 min)**
   - Explicar importancia de control de costos
   - Mostrar budget configurado
   - Estrategias de optimización
   - Conclusiones finales

### Demo Interactiva

**Script sugerido**:

```bash
# 1. Mostrar servicios corriendo
systemctl status node_exporter
systemctl status orders-app

# 2. Ver métricas localmente
curl http://localhost:9100/metrics | grep node_cpu
curl http://localhost:8000/metrics | grep orders_

# 3. Generar tráfico
curl -X POST http://localhost:8000/simulate?count=50

# 4. Ir a Grafana Cloud
# Mostrar dashboard actualizándose en tiempo real

# 5. Generar alerta (opcional)
# Ejecutar stress test de CPU
stress-ng --cpu 4 --timeout 60s
# Ver alerta disparándose en Grafana
```

---

## ❓ Preguntas Frecuentes de Estudiantes

### Q1: "¿Necesito realmente una instancia EC2?"

**A**: Para el examen completo sí, porque CloudWatch requiere recursos AWS reales. Alternativas:
- Usar Free Tier de AWS (12 meses gratis)
- Usar instancia t2.micro o t3.micro (económica)
- Apagar cuando no estén trabajando
- Usar AWS Academy credits si están disponibles

### Q2: "¿Grafana Cloud es gratis?"

**A**: Sí, tiene un plan gratuito que incluye:
- 10K series de métricas
- 14 días de retención
- 3 usuarios
- Más que suficiente para el examen

### Q3: "¿Puedo usar otras herramientas?"

**A**: Los requerimientos especifican Prometheus, Grafana Cloud y CloudWatch. Si quieren agregar herramientas adicionales (como Loki para logs), está bien como extra, pero deben cumplir los requisitos base.

### Q4: "¿Cuánto cuesta ejecutar esto en AWS?"

**A**: Costos estimados mensuales:
- EC2 t3.micro: ~$7.50/mes (o gratis en Free Tier)
- CloudWatch: Primeras 10 alarmas gratis
- CloudWatch dashboards: $3/mes
- Data transfer: ~$1-2/mes
- **Total**: ~$10-15/mes (o casi gratis con Free Tier)

### Q5: "¿Por qué Python Y Node.js en el repo?"

**A**: Se incluyen ambas opciones para que los estudiantes elijan el lenguaje con el que se sientan más cómodos. Solo necesitan implementar una.

### Q6: "¿Cómo sé si mis métricas están llegando a Grafana Cloud?"

**A**: 
```
1. Ir a Grafana Cloud → Explore
2. Seleccionar data source de Prometheus
3. Ejecutar query: up{job="node_exporter"}
4. Debería mostrar value = 1
```

---

## 🎨 Criterios de Evaluación - Desglose

### Excelente (90-100%)
- Todos los componentes funcionando perfectamente
- Documentación exhaustiva y clara
- Código limpio y bien comentado
- Extras: diagramas, automatización adicional
- Demostración de entendimiento profundo en README

### Bueno (80-89%)
- Todos los componentes funcionando
- Documentación completa
- Código funcional
- Cumple todos los requisitos base
- README claro y detallado

### Satisfactorio (70-79%)
- Mayoría de componentes funcionando
- Alguna documentación faltante o poco clara
- Código funciona pero podría estar mejor organizado
- Cumple requisitos mínimos

### Necesita Mejora (<70%)
- Componentes faltantes o no funcionando
- Documentación insuficiente
- Código con errores
- No demuestra comprensión de conceptos

---

## 🔧 Troubleshooting Común

### Problema 1: "No veo métricas en Grafana Cloud"

**Diagnóstico**:
```bash
# Verificar Prometheus está corriendo
ps aux | grep prometheus

# Ver logs
tail -f /var/log/prometheus/prometheus.log

# Verificar conectividad
curl -v https://prometheus-prod-XX.grafana.net/api/prom/push
```

**Soluciones**:
- Verificar credenciales en `prometheus.yml`
- Verificar firewall/security groups
- Esperar 2-3 minutos para primera sincronización

### Problema 2: "Alarmas de CloudWatch no se disparan"

**Diagnóstico**:
```bash
# Verificar SNS topic
aws sns list-topics

# Verificar suscripciones
aws sns list-subscriptions

# Ver estado de alarmas
aws cloudwatch describe-alarms
```

**Soluciones**:
- Confirmar email de SNS desde inbox
- Verificar umbral de alarma es alcanzable
- Verificar período de evaluación

### Problema 3: "Aplicación no genera métricas"

**Diagnóstico**:
```bash
# Verificar app corriendo
curl http://localhost:8000/health

# Ver logs de la app
journalctl -u orders-app -f

# Verificar endpoint de métricas
curl http://localhost:8000/metrics
```

**Soluciones**:
- Reinstalar dependencias: `pip install -r requirements.txt`
- Verificar puerto no está ocupado: `netstat -tulpn | grep 8000`
- Revisar permisos de usuario

---

## 📚 Recursos Adicionales para Estudiantes

### Tutoriales Recomendados
1. [Prometheus Getting Started](https://prometheus.io/docs/prometheus/latest/getting_started/)
2. [PromQL for Humans](https://timber.io/blog/promql-for-humans/)
3. [Grafana Fundamentals](https://grafana.com/tutorials/grafana-fundamentals/)
4. [AWS CloudWatch Tutorial](https://aws.amazon.com/cloudwatch/getting-started/)

### Videos Útiles
- "Prometheus Monitoring 101" - TechWorld with Nana
- "Complete Grafana Tutorial" - DevOps Toolkit
- "AWS CloudWatch in 10 Minutes" - AWS Official

### Comunidades
- r/devops - Reddit
- Prometheus Users Google Group
- Grafana Community Forums
- AWS re:Post

---

## ✅ Checklist de Revisión del Instructor

Al revisar el examen de un estudiante:

- [ ] **Repositorio accesible**: Link funciona, repo es público
- [ ] **Estructura correcta**: Carpetas organizadas como se especifica
- [ ] **Prometheus/Grafana**:
  - [ ] prometheus.yml presente y correctamente configurado
  - [ ] queries.txt con al menos 3 consultas PromQL
  - [ ] Captura de dashboard visible
  - [ ] Alerta configurada (visual o en archivo)
- [ ] **Métrica personalizada**:
  - [ ] Código de aplicación presente
  - [ ] Al menos 1 métrica custom implementada
  - [ ] Endpoint /metrics funcional (verificable en captura)
  - [ ] Captura muestra métrica en Grafana
- [ ] **CloudWatch**:
  - [ ] JSON de dashboard exportado
  - [ ] Al menos 3 métricas diferentes
  - [ ] JSON de alarmas presentes
  - [ ] Captura de dashboard y alarmas
- [ ] **Costos**:
  - [ ] Configuración de budget presente
  - [ ] Explicación de FinOps incluida
  - [ ] Captura de presupuesto
  - [ ] Relación con optimización explicada
- [ ] **README principal**:
  - [ ] Descripción general completa
  - [ ] Herramientas listadas
  - [ ] Pasos de configuración detallados
  - [ ] Conclusión sobre observabilidad
  - [ ] Bien formateado, sin errores graves

**Comentarios adicionales**: _______________________________

---

## 🎓 Lecciones Clave que los Estudiantes Deben Llevarse

1. **Observabilidad ≠ Monitoreo**: 
   - Monitoreo: "¿Está caído?"
   - Observabilidad: "¿Por qué está lento? ¿Qué cambió? ¿Cuál es el impacto?"

2. **Métricas son datos, no respuestas**:
   - Necesitas contexto y análisis
   - Correlación entre métricas de infra y negocio

3. **Alertas inteligentes > Alertas ruidosas**:
   - Pocas alertas bien configuradas
   - Con contexto y runbooks
   - Evitar fatiga de alertas

4. **FinOps es responsabilidad de todos**:
   - No solo de finanzas
   - Desarrolladores deben entender costos de sus decisiones
   - Observabilidad permite optimización basada en datos

5. **Automatización es clave**:
   - Scripts para configuración
   - IaC cuando sea posible
   - Alertas automáticas, no monitoreo manual

---

**¡Éxito en la presentación! 🚀**

Este material proporciona una base sólida para que los estudiantes comprendan e implementen una solución completa de observabilidad en entornos cloud reales.

