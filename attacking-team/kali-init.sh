#!/bin/bash

echo "=== Inicializando contenedor Kali para laboratorio de seguridad ==="

# Actualizar paquetes
echo "Actualizando lista de paquetes..."
apt update -qq

# Instalar herramientas esenciales de red
echo "Instalando herramientas de red..."
apt install -y \
    iputils-ping \
    iproute2 \
    nmap \
    netcat-traditional \
    traceroute \
    dnsutils \
    curl \
    wget \
    net-tools \
    tcpdump \
    arp-scan \
    masscan

# Verificar instalación de nmap
echo "Verificando instalación de nmap..."
if command -v nmap &> /dev/null; then
    echo "✅ nmap instalado correctamente: $(nmap --version | head -1)"
else
    echo "❌ Error: nmap no se instaló correctamente"
    exit 1
fi

# Verificar capacidades de red
echo "Verificando capacidades de red..."
if ip link show &> /dev/null; then
    echo "✅ Comandos de red disponibles"
else
    echo "❌ Error: Comandos de red no disponibles"
fi

# Mostrar información de red
echo "=== Información de red ==="
echo "Interfaces de red disponibles:"
ip addr show | grep -E "^[0-9]+:" | cut -d: -f2 | sed 's/^ */- /'

echo ""
echo "Rutas disponibles:"
ip route show

echo ""
echo "=== Contenedor listo para pentesting ==="
echo "Herramientas disponibles:"
echo "- nmap: Escáner de puertos y red"
echo "- ping: Pruebas de conectividad"
echo "- traceroute: Trazado de rutas"
echo "- netcat: Transferencia de datos por red"
echo "- tcpdump: Captura de paquetes"
echo "- arp-scan: Descubrimiento de hosts por ARP"

echo ""
echo "Scripts disponibles:"
echo "- /workspace/verify-lab.sh: Verificar configuración del laboratorio"
echo "- /workspace/pentesting-commands.sh: Comandos útiles y descubrimiento automático"

echo ""
echo "Ejecutando verificación automática..."
bash /workspace/verify-lab.sh

# Ejecutar bash interactivo
exec /bin/bash