# Victim-team

**Proyecto:** LAB-SEGURIDAD — victim-team

**Integrantes:**

- Gutiérrez Guerrero Aldair Antonio
- Medrano Marín Martín Eduardo
- Miranda Maza Jeyson Augusto
- Salcedo Padilla Glenn Eduardo

## Propósito

Este submódulo contiene la máquina víctima (Metasploitable) configurada como contenedor Docker para prácticas de análisis y explotación controlada. Está intencionadamente vulnerable y se mantiene aislada en la red `lab-net` para evitar conexiones no deseadas hacia o desde Internet.

## Imagen usada

- `tleemcjr/metasploitable2` (imagen comunitaria que replica Metasploitable2 basada en Ubuntu Hardy 8.04).

URL: https://hub.docker.com/r/tleemcjr/metasploitable2

**Nota sobre la configuración:** La imagen base es muy antigua (Ubuntu Hardy 8.04) y no soporta Python 3. Se creó un `Dockerfile` personalizado que intenta instalar `supervisord` para gestionar servicios, pero si falla, utiliza un script de inicio (`start.sh`) que arranca los servicios manualmente (SSH, Apache2, MySQL).

## Archivos principales

- `docker-compose.yml` — Define el contenedor víctima y su configuración
- `metasploitable/Dockerfile` — Imagen personalizada con servicios vulnerables
- `metasploitable/supervisord.conf` — Configuración de supervisord para gestión de servicios
- `metasploitable/start.sh` — Script de arranque que inicia los servicios principales

### Estructura del servicio

- **Servicio:** `metasploitable` (contenedor víctima)
- **Volúmenes:**
  - `metasploitable-data` → `/opt/metasploitable-data` (logs, archivos, pruebas persistentes)
  - `./workspace` → `/workspace` (compartido para transferir archivos)
- **Red:** `lab-net-internal` (red interna aislada)
- **Credenciales por defecto:** `root:toor`

## Puertos expuestos

El contenedor expone los siguientes servicios vulnerables:

| Puerto Host | Puerto Contenedor | Servicio |
|-------------|-------------------|----------|
| 2222 | 22 | SSH (OpenSSH) |
| 8080 | 80 | Apache2 (HTTP) |
| 2121 | 21 | FTP (vsftpd) |
| 2323 | 23 | Telnet |
| 3306 | 3306 | MySQL |
| 5432 | 5432 | PostgreSQL |
| 139 | 139 | Samba (NetBIOS) |
| 445 | 445 | Samba (SMB) |
| 111 | 111 | RPC |
| 2049 | 2049 | NFS |
| 6667 | 6667 | IRC |
| 8009 | 8009 | Apache Tomcat AJP |
| 8180 | 8080 | Apache Tomcat HTTP |
| 25 | 25 | SMTP (Postfix) |
| 110 | 110 | POP3 (Dovecot) |
| 143 | 143 | IMAP (Dovecot) |

## Levantamiento de la víctima

Desde el directorio `victim-team`:

```bash
# Construir y levantar el contenedor
docker compose up -d --build

# Comprobar estado
docker compose ps

# Ver logs en tiempo real
docker compose logs -f metasploitable
```

### En caso de problemas

Si el contenedor no arranca correctamente:

```bash
# Detener y eliminar contenedor + imágenes locales
docker compose down --rmi local --remove-orphans

# Reconstruir desde cero
docker compose up -d --build

# Verificar logs de errores
docker compose logs metasploitable
```

## Verificación de servicios

### 1. Verificar que el contenedor está corriendo

```bash
docker compose ps
# Debería mostrar STATUS: Up X seconds (healthy)
```

### 2. Obtener la IP del contenedor

```bash
# Método 1: Usando docker inspect
docker inspect -f '{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}' metasploitable

# Método 2: Desde dentro del contenedor
docker exec metasploitable hostname -I

# Método 3: Ver toda la configuración de red
docker inspect metasploitable | grep -A 20 NetworkSettings
```

### 3. Verificar servicios en ejecución

```bash
# Ver procesos de servicios principales
docker exec metasploitable ps aux | grep -E '(sshd|apache2|mysqld)' | grep -v grep

# Verificar puertos abiertos dentro del contenedor
docker exec metasploitable netstat -tlnp
```

### 4. Probar conectividad a servicios

Desde el host o desde otro contenedor en la red `lab-net-internal`:

```bash
# SSH (puerto 2222 en el host)
ssh root@localhost -p 2222
# Password: toor

# Apache (puerto 8080 en el host)
curl http://localhost:8080

# MySQL (puerto 3306)
mysql -h localhost -P 3306 -u root

# Escaneo básico con nmap (desde el host)
nmap -p 2222,8080,3306 localhost
```

### 5. Acceder al contenedor

```bash
# Acceso interactivo como root
docker exec -it metasploitable bash

# Ejecutar comando único
docker exec metasploitable ls -la /
```

## Verificaciones de aislamiento

### Verificar que NO tiene acceso a Internet

La víctima **no** debe tener egress a Internet para mantener el aislamiento:

```bash
# Debe fallar o timeout
docker exec metasploitable ping -c 3 8.8.8.8 || echo "✓ Sin acceso a Internet - correcto"

# Verificar configuración de red
docker exec metasploitable ip route
```

### Verificar acceso desde el atacante

Desde el contenedor atacante (Kali), deberías poder alcanzar la víctima:

```bash
# Obtener IP de metasploitable
VICTIM_IP=$(docker inspect -f '{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}' metasploitable)

# Desde Kali
docker exec kali ping -c 3 $VICTIM_IP
docker exec kali nmap -sV $VICTIM_IP
```

## Persistencia y backups

- Respaldar el volumen `metasploitable-data` antes de pruebas destructivas:

```bash
mkdir -p ../sf-backups
docker run --rm -v metasploitable-data:/volume -v "$(pwd)/../sf-backups":/backup alpine \
  sh -c "cd /volume && tar czf /backup/metasploitable-data-$(date +%F_%T).tar.gz ."
```

## Documentación de cambios realizados

### Problema inicial
El contenedor no arrancaba con el error:
```
exec: "supervisord": executable file not found in $PATH
```

### Causa
La imagen base `tleemcjr/metasploitable2` usa Ubuntu Hardy (8.04), una versión muy antigua que:
- No tiene Python 3 disponible en sus repositorios
- No soporta paquetes modernos como `supervisor` vía apt
- La instalación de `supervisor` via pip fallaba silenciosamente

### Solución implementada

1. **Dockerfile modificado** (`metasploitable/Dockerfile`):
   - Instalación de Python 2.7 y herramientas necesarias
   - Intento de instalación de `supervisor` con tolerancia a errores
   - Creación de directorios necesarios para logs

2. **Script de inicio robusto** (`metasploitable/start.sh`):
   - Intenta encontrar y usar `supervisord` si está disponible
   - **Fallback automático:** Si `supervisord` no se encuentra, inicia los servicios manualmente:
     - SSH (`/usr/sbin/sshd -D`)
     - Apache2 (`/usr/sbin/apache2ctl -D FOREGROUND`)
     - MySQL (`/usr/bin/mysqld_safe`)
   - Mantiene el contenedor activo con `tail -f /dev/null`

3. **Resultado:**
   - El contenedor arranca exitosamente
   - Pasa el healthcheck definido en docker-compose.yml
   - Los servicios principales están operativos y accesibles

### Verificación del fix

```bash
# Verificar que el contenedor está healthy
docker compose ps
# STATUS: Up X seconds (healthy)

# Ver qué servicios están corriendo
docker exec metasploitable ps aux | grep -E '(sshd|apache2|mysqld)' | grep -v grep

# Resultado esperado:
# root ... /usr/sbin/sshd -D
# root ... /usr/sbin/apache2 -D FOREGROUND
# mysql ... /usr/sbin/mysqld ...
```

## Buenas prácticas

- **No montar directorios sensibles** del host dentro de la víctima
- **Evitar `--privileged`** o flags que eleven privilegios innecesariamente
- **Aislamiento de red:** Mantener la víctima en red interna sin acceso a Internet
- **Credenciales conocidas:** Cambiar o rotar credenciales después de cada sesión de práctica
- **Backups regulares:** Respaldar el volumen antes de pruebas destructivas
- **Si es necesario probar escalados de privilegio a nivel kernel** o exploits que interactúan con el kernel, usar una VM completa (VirtualBox/VMware) en lugar de un contenedor

## Troubleshooting

### El contenedor está en estado "Restarting"

```bash
# Ver logs para identificar el error
docker compose logs metasploitable --tail=50

# Verificar que los archivos existen
ls -la metasploitable/
# Debe mostrar: Dockerfile, supervisord.conf, start.sh
```

### No puedo conectarme a los servicios

```bash
# Verificar que los puertos están mapeados
docker compose ps
# o
docker port metasploitable

# Verificar que los servicios están corriendo
docker exec metasploitable ps aux | grep -E '(sshd|apache2|mysqld)'
```

### Necesito reiniciar solo un servicio

```bash
# SSH
docker exec metasploitable pkill sshd
docker exec metasploitable /usr/sbin/sshd -D &

# Apache2
docker exec metasploitable /usr/sbin/apache2ctl restart

# MySQL
docker exec metasploitable /etc/init.d/mysql restart
```

### Restaurar a estado inicial

```bash
# Detener y eliminar todo
docker compose down -v --rmi local

# Reconstruir desde cero
docker compose up -d --build
```

---