# Attacking-team

**Proyecto:** LAB-SEGURIDAD — attacking-team

**Integrantes:**

- Gutiérrez Guerrero Aldair Antonio
- Medrano Marín Martín Eduardo
- Miranda Maza Jeyson Augusto
- Salcedo Padilla Glenn Eduardo

## Propósito

Este submódulo contiene la configuración y las instrucciones para desplegar el contenedor del equipo atacante (Kali Linux o Parrot con Metasploit). El atacante debe poder comunicarse con la víctima a través de la red `lab-net` y, si es necesario, con Internet mediante la red `internet`.

## Imagen usada

Recomendación de imágenes (usar una u otra según preferencia docente):

- `kalilinux/kali-rolling` — imagen base de Kali; instalar herramientas por `apt`.
- `parrotsec/metasploit:latest` — imagen Parrot con Metasploit preinstalado (conveniente si se prefiere Metasploit listo).

En los ejemplos de este repositorio se usó: `kalilinux/kali-rolling` (ajustable en `docker-compose.yml`).

## Archivo principal

`docker-compose.yml` (ubicado en `attacking-team/docker-compose.yml`) — contiene:

- Servicio `kali` (contenedor atacante)
- Volúmenes para persistencia:

  - `kali-home` → `/root` (persistencia del home/root)
  - `msf-db` → `/var/lib/postgresql` (base de datos de Metasploit)
  - `msf-config` → `/root/.msf4` (configuración de Metasploit)
  - `../workspace` → `/workspace` (carpeta compartida con el host para informes)

- Redes externas: `lab-net` y `internet`.

## Levantamiento del atacante

Desde `LAB-SEGURIDAD/attacking-team`:

```bash
docker compose up -d
# entrar al contenedor
docker exec -it kali /bin/bash
```

Dentro del contenedor (instalación inicial recomendada si se usa Kali):

```bash
apt update && apt -y full-upgrade
apt install -y metasploit-framework nmap nikto gobuster enum4linux smbclient postgresql vim
# iniciar PostgreSQL
service postgresql start
# inicializar msfdb (si está disponible)
if command -v msfdb >/dev/null 2>&1; then
  msfdb init
fi
```

## Conectar / desconectar acceso a Internet

- Desconectar acceso a Internet (quedará sólo en `lab-net`):

```bash
docker network disconnect internet kali
```

- Volver a conectar:

```bash
docker network connect internet kali
```

## Verificaciones recomendadas

- Comprobar que Kali puede hacer ping a la víctima:

```bash
docker exec -it kali bash -lc "ping -c 3 metasploitable"
```

- Comprobar que Kali tiene (o no) egress a Internet:

```bash
docker exec -it kali bash -lc "ping -c 3 8.8.8.8 || echo 'Sin acceso a Internet'"
```

## Backups

Los volúmenes `msf-db` y `msf-config` almacenan datos que deben respaldarse periódicamente. Ejemplo de respaldo:

```bash
mkdir -p ../msf-backups
docker run --rm -v msf-db:/volume -v "$(pwd)/../msf-backups":/backup alpine \
  sh -c "cd /volume && tar czf /backup/msf-db-$(date +%F_%T).tar.gz ."
```

## Entregables / outputs

- Comandos ejecutados y salidas en la carpeta `workspace/` (montada con el host): informes, capturas y archivos de evidencia.

---

## Configuración Técnica Actualizada

### Capacidades de Red Configuradas
- **NET_RAW**: Permite el uso de raw sockets para herramientas como nmap
- **NET_ADMIN**: Permite configuración avanzada de red
- **SYS_ADMIN**: Permite operaciones administrativas del sistema

### Herramientas Instaladas Automáticamente
El contenedor ahora instala automáticamente:
- `nmap` - Escáner de puertos y red
- `iputils-ping` - Herramientas de ping
- `iproute2` - Herramientas de red avanzadas
- `netcat-traditional` - Transferencia de datos por red
- `traceroute` - Trazado de rutas
- `dnsutils` - Herramientas DNS
- `tcpdump` - Captura de paquetes
- `arp-scan` - Descubrimiento de hosts por ARP
- `masscan` - Escáner de puertos rápido

### Scripts Incluidos
- `kali-init.sh` - Script de inicialización automática
- `pentesting-commands.sh` - Comandos útiles y funciones de pentesting

## Comandos de Red para lab-net-internal

### Descubrimiento de Red
```bash
# Descubrir hosts en la red interna (ajusta según tu configuración)
nmap -sn 172.20.0.0/24    # Red típica de Docker
nmap -sn 10.0.0.0/24      # Alternativa común
arp-scan -l               # Descubrimiento por ARP

# Ver información de red local
ip addr show              # Interfaces disponibles
ip route show             # Rutas configuradas
```

### Escaneo de Puertos en la Red Interna
```bash
# Escaneo básico de host específico
nmap <IP_TARGET>

# Escaneo completo de puertos
nmap -p- <IP_TARGET>

# Escaneo agresivo con detección de OS y servicios
nmap -A <IP_TARGET>

# Escaneo de puertos específicos comunes
nmap -p 22,80,443,8080,3389,135,139,445 <IP_TARGET>

# Escaneo UDP (más lento)
nmap -sU <IP_TARGET>
```

### Comandos de Conectividad
```bash
# Test de conectividad básica
ping <IP_TARGET>

# Trazado de ruta
traceroute <IP_TARGET>

# Test de puerto específico
nc -zv <IP_TARGET> <PORT>

# Escaneo rápido con masscan
masscan -p1-65535 <IP_TARGET> --rate=1000
```

### Uso de Scripts Incluidos
```bash
# Cargar funciones útiles
source /workspace/pentesting-commands.sh

# Descubrir red automáticamente
/workspace/pentesting-commands.sh discover

# Ver comandos disponibles
/workspace/pentesting-commands.sh
```

## Solución de Problemas

### Si nmap no funciona:
1. Verifica las capacidades: `capsh --print`
2. Verifica la instalación: `which nmap && nmap --version`
3. Prueba comandos básicos: `ping 8.8.8.8`

### Si no encuentras hosts en lab-net-internal:
1. Verifica las interfaces: `ip addr show`
2. Identifica la red interna: `ip route show`
3. Escanea diferentes rangos según tu configuración

---
