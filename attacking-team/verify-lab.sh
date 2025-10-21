#!/bin/bash

echo "=== Script de Verificación del Laboratorio de Pentesting ==="
echo ""

# Función para verificar comando
check_command() {
    local cmd=$1
    local desc=$2
    
    if command -v "$cmd" &> /dev/null; then
        echo "✅ $desc: $cmd instalado"
        if [[ "$cmd" == "nmap" ]]; then
            echo "   Versión: $(nmap --version 2>/dev/null | head -1)"
        fi
    else
        echo "❌ $desc: $cmd NO ENCONTRADO"
        return 1
    fi
}

# Verificar herramientas esenciales
echo "1. Verificando herramientas instaladas:"
check_command "nmap" "Escáner de red"
check_command "ping" "Conectividad básica"
check_command "traceroute" "Trazado de rutas"
check_command "nc" "Netcat"
check_command "arp-scan" "Escáner ARP"
check_command "masscan" "Escáner rápido"
echo ""

# Verificar capacidades de red
echo "2. Verificando capacidades de red:"
if ip link show &> /dev/null; then
    echo "✅ Comandos de red (iproute2) disponibles"
else
    echo "❌ Comandos de red NO disponibles"
fi

if ping -c 1 -W 2 8.8.8.8 &> /dev/null; then
    echo "✅ Conectividad a Internet disponible"
else
    echo "⚠️  Sin conectividad a Internet (normal si solo está en red interna)"
fi
echo ""

# Mostrar información de red
echo "3. Información de red actual:"
echo "Interfaces disponibles:"
ip addr show 2>/dev/null | grep -E "^[0-9]+:" | sed 's/^/   /'

echo ""
echo "Rutas configuradas:"
ip route show 2>/dev/null | sed 's/^/   /'
echo ""

# Sugerir comandos de descubrimiento
echo "4. Comandos sugeridos para descubrir lab-net-internal:"
echo ""

# Detectar posibles redes internas
ip addr show 2>/dev/null | grep -E "inet.*scope global" | awk '{print $2}' | while read subnet; do
    if [[ "$subnet" != "127.0.0.1"* ]]; then
        network=$(echo $subnet | cut -d'/' -f1 | cut -d'.' -f1-3)
        cidr=$(echo $subnet | cut -d'/' -f2)
        echo "   Red detectada: $subnet"
        echo "   Comando de descubrimiento: nmap -sn ${network}.0/${cidr}"
        echo "   Ejemplo específico: nmap -sS ${network}.1"
        echo ""
    fi
done

echo "5. Scripts útiles disponibles:"
if [[ -f "/workspace/pentesting-commands.sh" ]]; then
    echo "✅ /workspace/pentesting-commands.sh disponible"
    echo "   Uso: source /workspace/pentesting-commands.sh"
    echo "   Descubrimiento automático: /workspace/pentesting-commands.sh discover"
else
    echo "❌ Scripts de pentesting no encontrados"
fi
echo ""

echo "=== Verificación completada ==="
echo "Si todo está en ✅, tu laboratorio está listo para pentesting en lab-net-internal"