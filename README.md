# Lab Seguridad Informática (Laboratorio de Vulnerabilidad)

**Asignatura:** Seguridad Informática — IX Semestre

**Integrantes:**

* Gutiérrez Guerrero Aldair Antonio
* Medrano Marín Martín Eduardo
* Miranda Maza Jeyson Augusto
* Salcedo Padilla Glenn Eduardo

---

## Resumen general

Este repositorio contiene la infraestructura y la documentación para realizar un laboratorio de pruebas de penetración controladas usando contenedores Docker. El objetivo del laboratorio es practicar técnicas de reconocimiento, enumeración, análisis de vulnerabilidades y explotación en un entorno aislado y reproducible. Toda la actividad se realiza únicamente en los contenedores provistos y en redes controladas.

Los siguientes subdirectorios contienen despliegues separados para el equipo atacante (`attacking-team`) y la máquina víctima (`victim-team`).

### Estructura del repositorio

```
LAB-SEGURIDAD/
├─ attacking-team/
│  ├─ msf-backups/
│  ├─ workspace/
│  ├─ docker-compose.yml
│  └─ README.md
├─ victim-team/
│  ├─ sf-backups/
│  ├─ workspace/
│  ├─ docker-compose.yml
│  └─ README.md
└─ README.md  (este archivo)
```

---

## Redes definidas para el laboratorio

Se emplean **dos** redes Docker con propósitos distintos para garantizar control y aislamiento. En este documento usamos los nombres claros y descriptivos que definimos en el laboratorio:

* `lab-net-internal` — red interna **sin** salida a Internet (isolated).
* `lab-net-internet`  — red puente con salida a Internet (egress).

### 1. `lab-net-internal` (red interna)

* **Tipo:** `bridge` con la opción `internal=true`.
* **Propósito:** red aislada exclusivamente para la comunicación entre la máquina víctima (Metasploitable) y el equipo atacante (Kali/Parrot). Esta red **no** tiene egress a Internet, evitando que la víctima pueda conectarse fuera del laboratorio.
* **Uso:** conectar siempre la máquina víctima y, cuando se desee, el atacante para realizar pruebas. **La víctima debe estar únicamente en `lab-net-internal`.**

### 2. `lab-net-internet` (red con Internet)

* **Tipo:** `bridge` normal.
* **Propósito:** red con salida a Internet. Solo el contenedor atacante puede conectarse a esta red —de forma opcional— para descargar herramientas, consultar CVE o acceder a repositorios remotos. La máquina víctima **no** debe estar conectada a esta red.
* **Uso:** conectar/desconectar dinámicamente el contenedor atacante según necesidad mediante `docker network connect/disconnect`.

> **Regla de seguridad:** nunca exponer puertos del contenedor víctima al host mediante `ports:`. Mantener la víctima únicamente en `lab-net-internal` asegura que sus servicios no estén accesibles desde la red del host o Internet.

---

## Cómo validar si las redes existen

Ejecuta estos comandos en tu WSL/Ubuntu para comprobar el estado de las redes Docker:

```bash
# 1) Listar todas las redes Docker
docker network ls

# 2) Inspeccionar la red específica y ver contenedores conectados
# (muestra gateway, subred y contenedores conectados)
docker network inspect lab-net-internal

docker network inspect lab-net-internet

# 3) Comprobar si una red concreta existe (salida vacía -> no existe)
if docker network ls --format '{{.Name}}' | grep -q '^lab-net-internal$'; then echo 'lab-net-internal existe'; else echo 'lab-net-internal NO existe'; fi
```

La sección `Containers` de `docker network inspect` muestra qué contenedores forman parte de la red (nombre, endpoint, IP asignada). Si `Containers` está vacío (`{}`) la red está libre.

---

## Cómo crear las redes (crear una sola vez)

Pega uno de los siguientes bloques según prefieras **sin subred fija** (más simple) o **con subred fija** (útil para documentación y reproducibilidad).

### Opción A — creación simple (recomendada)

```bash
# red aislada SIN Internet (victim + attacker)
docker network create --driver bridge --internal lab-net-internal

# red con salida a Internet (solo atacante)
docker network create --driver bridge lab-net-internet
```

### Opción B — creación con subred/gateway fija (opcional)

> Usa esta opción sólo si entiendes las subredes y no hay conflicto en tu host.

```bash
# lab-net-internal con subred fija
docker network create --driver bridge --internal \
  --subnet 172.25.0.0/24 --gateway 172.25.0.1 lab-net-internal

# lab-net-internet con subred fija
docker network create --driver bridge \
  --subnet 172.26.0.0/24 --gateway 172.26.0.1 lab-net-internet
```

---

## Cómo usar las redes desde `docker-compose`

Si creas las redes manualmente y quieres que `docker-compose` las use sin intentar crearlas, declara las redes como `external: true` en tus `docker-compose.yml`. Ejemplo (victim):

```yaml
networks:
  lab-net-internal:
    external: true
```

En los `docker-compose.yml` del atacante declara ambas redes (intern y internet) como `external: true` para que el contenedor atacante quede conectado a ambas.

---

## Comprobaciones rápidas después de levantar los contenedores

* Ver qué contenedores están en cada red:

```bash
docker network inspect lab-net-internal --format '{{json .Containers}}' | jq || docker network inspect lab-net-internal

docker network inspect lab-net-internet --format '{{json .Containers}}' | jq || docker network inspect lab-net-internet
```

* Ver las redes y direcciones de un contenedor (ej: `kali` o `metasploitable`):

```bash
docker inspect --format '{{range $k,$v := .NetworkSettings.Networks}}{{printf "%s -> %s
" $k $v.IPAddress}}{{end}}' kali
```

* Desde el atacante (debe poder acceder a Internet y a la víctima):

```bash
docker exec -it kali bash -lc "ip route; ping -c 3 8.8.8.8; ping -c 3 metasploitable"
```

* Desde la víctima (no debe tener egress a Internet):

```bash
docker exec -it metasploitable bash -lc "ip route || true; ping -c 3 8.8.8.8 || echo 'Sin egress — correcto'"
```

---

## Recursos adicionales

### Guías y comandos útiles

* **[Comandos de Nmap](attacking-team/commands-nmap.md)** — Guía completa de escaneo de puertos, detección de servicios, análisis de vulnerabilidades y técnicas avanzadas con Nmap.

---

