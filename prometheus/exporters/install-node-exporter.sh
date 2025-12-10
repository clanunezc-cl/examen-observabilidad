#!/bin/bash
# Script para instalar Node Exporter en EC2 Linux

# Variables
NODE_EXPORTER_VERSION="1.7.0"
DOWNLOAD_URL="https://github.com/prometheus/node_exporter/releases/download/v${NODE_EXPORTER_VERSION}/node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64.tar.gz"

# Descargar Node Exporter
echo "Descargando Node Exporter v${NODE_EXPORTER_VERSION}..."
cd /tmp
wget ${DOWNLOAD_URL}
tar xvfz node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64.tar.gz

# Mover binario
echo "Instalando Node Exporter..."
sudo mv node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64/node_exporter /usr/local/bin/
sudo chmod +x /usr/local/bin/node_exporter

# Crear usuario para Node Exporter
sudo useradd -rs /bin/false node_exporter

# Crear servicio systemd
echo "Creando servicio systemd..."
sudo tee /etc/systemd/system/node_exporter.service > /dev/null <<EOF
[Unit]
Description=Node Exporter
After=network.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=multi-user.target
EOF

# Iniciar y habilitar el servicio
sudo systemctl daemon-reload
sudo systemctl start node_exporter
sudo systemctl enable node_exporter

# Verificar estado
sudo systemctl status node_exporter

echo "Node Exporter instalado exitosamente!"
echo "Accede a las métricas en: http://localhost:9100/metrics"

