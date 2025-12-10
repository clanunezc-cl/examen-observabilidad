#!/bin/bash

# Script de instalación completa para el examen de observabilidad
# Este script automatiza la instalación de todos los componentes

set -e  # Salir si hay errores

echo "========================================"
echo "Instalación del Sistema de Observabilidad"
echo "========================================"
echo ""

# Detectar sistema operativo
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$NAME
else
    echo "No se pudo detectar el sistema operativo"
    exit 1
fi

echo "Sistema operativo detectado: $OS"
echo ""

# Función para instalar en Amazon Linux
install_amazon_linux() {
    echo "Instalando en Amazon Linux..."
    sudo yum update -y
    sudo yum install -y git wget curl python3 python3-pip
}

# Función para instalar en Ubuntu
install_ubuntu() {
    echo "Instalando en Ubuntu..."
    sudo apt update
    sudo apt install -y git wget curl python3 python3-pip
}

# Instalar herramientas básicas según el OS
if [[ "$OS" == *"Amazon Linux"* ]]; then
    install_amazon_linux
elif [[ "$OS" == *"Ubuntu"* ]]; then
    install_ubuntu
else
    echo "Sistema operativo no soportado: $OS"
    exit 1
fi

echo ""
echo "✓ Herramientas básicas instaladas"
echo ""

# Instalar Node Exporter
echo "Instalando Node Exporter..."
cd prometheus/exporters
chmod +x install-node-exporter.sh
sudo ./install-node-exporter.sh
cd ../..

echo ""
echo "✓ Node Exporter instalado"
echo ""

# Instalar dependencias de Python para la aplicación
echo "Instalando dependencias de la aplicación..."
cd app
pip3 install -r requirements.txt
cd ..

echo ""
echo "✓ Dependencias de Python instaladas"
echo ""

# Crear servicio systemd para la aplicación
echo "Configurando servicio de la aplicación..."
sudo tee /etc/systemd/system/orders-app.service > /dev/null <<EOF
[Unit]
Description=Orders Processing Service
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$(pwd)/app
ExecStart=/usr/bin/python3 main.py
Restart=always

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl start orders-app
sudo systemctl enable orders-app

echo ""
echo "✓ Servicio de aplicación configurado"
echo ""

# Verificar servicios
echo "Verificando servicios..."
echo ""
echo "Node Exporter:"
sudo systemctl status node_exporter --no-pager | grep Active
echo ""
echo "Orders App:"
sudo systemctl status orders-app --no-pager | grep Active
echo ""

# Mostrar endpoints
echo "========================================"
echo "Instalación completada exitosamente!"
echo "========================================"
echo ""
echo "Endpoints disponibles:"
echo "  - Node Exporter: http://localhost:9100/metrics"
echo "  - Orders App: http://localhost:8000/"
echo "  - Orders Metrics: http://localhost:8000/metrics"
echo ""
echo "Próximos pasos:"
echo "  1. Configurar Grafana Cloud (ver README.md)"
echo "  2. Editar prometheus/prometheus.yml con tus credenciales"
echo "  3. Instalar y ejecutar Prometheus"
echo "  4. Configurar CloudWatch y AWS Budgets"
echo ""
echo "Para más información, consultar README.md"
echo ""

