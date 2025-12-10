# Checklist de Implementación del Examen

Use esta lista para verificar que ha completado todos los requisitos del examen.

## ✅ 1. Prometheus Cloud + Grafana Cloud para EC2 (25%)

### Configuración Básica
- [ ] Cuenta de Grafana Cloud creada
- [ ] Prometheus configurado con remote_write a Grafana Cloud
- [ ] Node Exporter instalado en EC2
- [ ] Target activo visible en Grafana Cloud

### Consultas PromQL
- [ ] Consulta 1 - CPU: `100 - (avg by (instance) (irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)`
- [ ] Consulta 2 - RAM: `((node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / node_memory_MemTotal_bytes) * 100`
- [ ] Consulta 3 - Disco: `((node_filesystem_size_bytes - node_filesystem_avail_bytes) / node_filesystem_size_bytes) * 100`

### Dashboard en Grafana
- [ ] Dashboard con nombre descriptivo creado
- [ ] Panel 1: Gráfico de CPU con alerta visual >80%
- [ ] Panel 2: Gráfico de Memoria
- [ ] Panel 3: Gráfico de Disco
- [ ] Alerta configurada para CPU >80%
- [ ] Captura de pantalla del dashboard guardada

### Archivos en Repositorio
- [ ] `prometheus/prometheus.yml` subido
- [ ] `prometheus/alloy-config.alloy` subido (opcional)
- [ ] `grafana/queries.txt` con las 3 consultas
- [ ] `grafana/dashboard.png` con captura
- [ ] `grafana/dashboard.json` exportado (opcional)

---

## ✅ 2. Métricas Personalizadas (20%)

### Aplicación Instrumentada
- [ ] Aplicación creada (Python o Node.js)
- [ ] Biblioteca de Prometheus client integrada
- [ ] Métrica personalizada definida (ejemplo: `orders_total`)
- [ ] Endpoint `/metrics` expuesto en puerto 8000

### Métricas Implementadas
- [ ] Al menos 1 Counter (ej: `orders_total`)
- [ ] Al menos 1 Gauge (ej: `orders_in_progress`)
- [ ] Al menos 1 Histogram (ej: `orders_duration_seconds`)
- [ ] Labels configurados correctamente

### Recolección
- [ ] Prometheus configurado para scrape de la app
- [ ] Métricas visibles en Grafana Cloud
- [ ] Dashboard creado con métricas personalizadas
- [ ] Captura de pantalla de las métricas

### Archivos en Repositorio
- [ ] `app/main.py` o `app/index.js` subido
- [ ] `app/requirements.txt` o `app/package.json` subido
- [ ] `app/README.md` con instrucciones
- [ ] Captura de dashboard con métricas personalizadas

---

## ✅ 3. Monitoreo con AWS CloudWatch (25%)

### Dashboard de CloudWatch
- [ ] Dashboard creado en CloudWatch
- [ ] Métrica 1: CPUUtilization
- [ ] Métrica 2: NetworkIn/NetworkOut
- [ ] Métrica 3: DiskReadBytes/DiskWriteBytes
- [ ] Al menos 3 métricas diferentes incluidas

### Alarmas
- [ ] SNS Topic creado para notificaciones
- [ ] Email suscrito y confirmado
- [ ] Alarma 1: High CPU (>80%)
- [ ] Alarma 2: Status Check Failed
- [ ] Alarma 3: Adicional (red, disco, etc.)
- [ ] Umbral y acción definidos correctamente

### Archivos en Repositorio
- [ ] `cloudwatch/cloudwatch-dashboard.json` exportado
- [ ] `cloudwatch/alarm-high-cpu.json`
- [ ] `cloudwatch/alarm-status-check.json`
- [ ] `cloudwatch/create-dashboard.sh`
- [ ] `cloudwatch/create-alarms.sh`
- [ ] `cloudwatch/screenshots/` con capturas
- [ ] `cloudwatch/README.md` con documentación

---

## ✅ 4. Observabilidad de Costos (20%)

### AWS Budgets
- [ ] AWS Budget creado (ejemplo: $100/mes)
- [ ] Alerta al 80% del presupuesto
- [ ] Alerta al 100% del presupuesto
- [ ] Alerta de proyección (forecasted)
- [ ] Email de notificaciones configurado

### Documentación FinOps
- [ ] Explicación de cómo se usa en FinOps
- [ ] Estrategias de optimización documentadas
- [ ] Relación costo-rendimiento explicada
- [ ] Mejores prácticas incluidas

### Archivos en Repositorio
- [ ] `costos/budget-config.json`
- [ ] `costos/create-budget.sh`
- [ ] `costos/README.md` completo con FinOps
- [ ] `costos/budget.png` con captura del presupuesto
- [ ] Explicación de cómo esto mejora control de costos

---

## ✅ 5. Entrega en GitHub (10%)

### Estructura del Repositorio
- [ ] Repositorio público en GitHub
- [ ] Estructura de carpetas correcta según recomendación
- [ ] Todos los archivos de configuración presentes
- [ ] Scripts de instalación incluidos
- [ ] Archivos sensibles excluidos (.gitignore)

### README.md Principal
- [ ] Descripción general del sistema
- [ ] Arquitectura documentada (diagrama opcional)
- [ ] Herramientas utilizadas listadas
- [ ] Pasos de configuración detallados
- [ ] Consultas y métricas documentadas
- [ ] Capturas de dashboards incluidas
- [ ] Conclusión sobre observabilidad y costos
- [ ] Referencias y recursos adicionales

### Documentación Adicional
- [ ] QUICKSTART.md para inicio rápido
- [ ] EXAMPLES.md con ejemplos de uso
- [ ] README.md en subdirectorios
- [ ] Comentarios en código

### Calidad de Presentación
- [ ] Markdown bien formateado
- [ ] Enlaces funcionando correctamente
- [ ] Imágenes cargadas y visibles
- [ ] Código con sintaxis highlighting
- [ ] Organización clara y profesional
- [ ] Sin errores ortográficos evidentes

---

## 📊 Autoevaluación de Puntaje

### Prometheus + Grafana (25 puntos)
- Muy buen desempeño (25): Todo configurado, 3+ paneles, alertas, documentación clara
- Buen desempeño (20): Configurado con 2-3 métricas, alerta básica
- Aceptable (15): Configuración parcial, métricas básicas
- Incipiente (7): Configuración incompleta, errores evidentes
- No logrado (0): No hay configuración funcional

**Mi puntaje estimado**: _____ / 25

### Métrica Personalizada (20 puntos)
- Muy buen desempeño (20): Métrica bien implementada, visible en Grafana, código limpio
- Buen desempeño (16): Implementada y visible, instrumentación parcial
- Aceptable (12): Métrica presente pero no en Grafana o código no reproducible
- Incipiente (6): Intento sin integración funcional
- No logrado (0): No hay métrica personalizada

**Mi puntaje estimado**: _____ / 20

### CloudWatch (25 puntos)
- Muy buen desempeño (25): Dashboard con 3+ métricas, alarmas con SNS, JSON exportado
- Buen desempeño (20): Dashboard con 2+ métricas, alarma básica
- Aceptable (15): Dashboard visible, configuración mínima
- Incipiente (7): Dashboard sin datos relevantes o errores
- No logrado (0): No hay dashboard ni alarmas

**Mi puntaje estimado**: _____ / 25

### Costos y FinOps (20 puntos)
- Muy buen desempeño (20): Budget configurado, alarmas, explicación completa de FinOps
- Buen desempeño (16): Budget configurado, explicación básica
- Aceptable (12): Evidencia básica, sin relación con optimización
- Incipiente (6): Herramienta mostrada sin configuración
- No logrado (0): No hay evidencia de Cost Explorer o budget

**Mi puntaje estimado**: _____ / 20

### Documentación y GitHub (10 puntos)
- Muy buen desempeño (10): Repo organizado, README completo, comunicación profesional
- Buen desempeño (8): Repo funcional, README claro, falta algún detalle
- Aceptable (6): README básico, estructura confusa
- Incipiente (3): Documentación mínima, sin estructura
- No logrado (0): No hay documentación o repo no disponible

**Mi puntaje estimado**: _____ / 10

---

## **PUNTAJE TOTAL ESTIMADO**: _____ / 100

---

## 📝 Notas Finales

### Antes de Entregar

- [ ] Revisar todos los archivos para errores tipográficos
- [ ] Verificar que todas las URLs y enlaces funcionen
- [ ] Probar scripts de instalación en ambiente limpio
- [ ] Validar que JSON está bien formateado
- [ ] Asegurar que credenciales sensibles no estén en repo
- [ ] Hacer commit final y push a GitHub
- [ ] Verificar que el repositorio sea público
- [ ] Probar clonar el repo desde otra cuenta

### Entrega

- [ ] URL del repositorio: _______________________________
- [ ] Fecha de entrega: _______________________________
- [ ] Nombre completo: _______________________________

---

## 🎯 Tips para Máximo Puntaje

1. **Completitud**: Asegúrate de tener TODOS los componentes
2. **Calidad**: Código limpio, bien comentado, siguiendo mejores prácticas
3. **Documentación**: README claro, paso a paso, con capturas
4. **Funcionamiento**: Todo debe ser reproducible por el instructor
5. **Profesionalismo**: Presentación clara, organizada, sin errores
6. **Extra Mile**: Considera agregar:
   - Diagrama de arquitectura
   - Scripts de automatización adicionales
   - Dashboard extra en Grafana
   - Documentación de troubleshooting
   - Video demo (opcional)

---

**¡Buena suerte con tu examen! 🚀**

