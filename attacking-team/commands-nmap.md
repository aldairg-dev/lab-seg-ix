# Comandos de Nmap - Guía de Escaneo

**Proyecto:** LAB-SEGURIDAD — attacking-team

**Integrantes:**
- Gutiérrez Guerrero Aldair Antonio
- Medrano Marín Martín Eduardo
- Miranda Maza Jeyson Augusto
- Salcedo Padilla Glenn Eduardo

## Introducción

Este documento contiene comandos esenciales de Nmap para realizar escaneos de puertos, detección de servicios, análisis de vulnerabilidades y técnicas avanzadas de reconocimiento en el laboratorio de seguridad.

**Target objetivo:** `metasploitable` (o usar IP: `172.20.0.10` si es necesario)

---

## 1. Escaneos Básicos de Puertos

### Ping scan (descubrir hosts activos)
```bash
nmap -sn metasploitable
```

### Escaneo rápido de puertos más comunes (top 100)
```bash
nmap metasploitable
```

### Escaneo de todos los puertos TCP (1-65535)
```bash
nmap -p- metasploitable
```

### Escaneo rápido de puertos específicos
```bash
nmap -p 21,22,23,80,443,445,3306 metasploitable
```

### Escaneo de rangos de puertos
```bash
nmap -p 1-1000 metasploitable
```

---

## 2. Tipos de Escaneo TCP/UDP

### TCP SYN Scan (stealth scan - requiere privilegios)
```bash
nmap -sS metasploitable
```

### TCP Connect Scan (sin privilegios root)
```bash
nmap -sT metasploitable
```

### UDP Scan (servicios como DNS, SNMP, DHCP)
```bash
nmap -sU metasploitable
```

### Escaneo combinado TCP + UDP
```bash
nmap -sS -sU -p T:80,443,U:53,161 metasploitable
```

### TCP ACK Scan (detectar firewalls)
```bash
nmap -sA metasploitable
```

### TCP FIN/NULL/Xmas Scans (evitar detección IDS)
```bash
nmap -sF metasploitable  # FIN scan
nmap -sN metasploitable  # NULL scan
nmap -sX metasploitable  # Xmas scan
```

---

## 3. Detección de Servicios y Versiones

### Detección de versiones de servicios (-sV)
```bash
nmap -sV metasploitable
```

### Detección agresiva de versiones
```bash
nmap -sV --version-intensity 9 metasploitable
```

### Detección ligera de versiones (más rápida)
```bash
nmap -sV --version-intensity 0 metasploitable
```

### Detección de servicios con todos los puertos
```bash
nmap -p- -sV metasploitable
```

---

## 4. Detección de Sistema Operativo

### Detección de OS básica
```bash
nmap -O metasploitable
```

### Detección agresiva de OS (incluye traceroute y scripts)
```bash
nmap -A metasploitable
```

### OS detection con guess agresivo
```bash
nmap -O --osscan-guess metasploitable
```

---

## 5. Escaneo con Scripts NSE (Nmap Scripting Engine)

### Escaneo con scripts por defecto
```bash
nmap -sC metasploitable
```

### Escaneo completo (versiones + OS + scripts)
```bash
nmap -A metasploitable
```

### Ejecutar scripts específicos de vulnerabilidades
```bash
nmap --script vuln metasploitable
```

### Scripts de fuerza bruta
```bash
nmap --script auth metasploitable
```

### Scripts de enumeración SMB
```bash
nmap --script smb-enum-shares,smb-enum-users -p 445 metasploitable
```

### Scripts para FTP
```bash
nmap --script ftp-anon,ftp-bounce,ftp-vsftpd-backdoor -p 21 metasploitable
```

### Scripts para SSH
```bash
nmap --script ssh-auth-methods,ssh-hostkey,ssh2-enum-algos -p 22 metasploitable
```

### Scripts para MySQL
```bash
nmap --script mysql-enum,mysql-info,mysql-vuln-cve2012-2122 -p 3306 metasploitable
```

### Scripts para HTTP
```bash
nmap --script http-enum,http-headers,http-methods,http-robots.txt -p 80,8080 metasploitable
```

### Ejecutar categorías completas de scripts
```bash
nmap --script discovery metasploitable    # Scripts de descubrimiento
nmap --script exploit metasploitable      # Scripts de explotación
nmap --script brute metasploitable        # Scripts de fuerza bruta
nmap --script malware metasploitable      # Detección de malware
```

---

## 6. Análisis de Vulnerabilidades

### Escaneo completo de vulnerabilidades
```bash
nmap --script vuln -sV -p- metasploitable
```

### Vulnerabilidades específicas por CVE
```bash
nmap --script vulners -sV metasploitable
```

### Vulnerabilidades SMB (EternalBlue, etc.)
```bash
nmap --script smb-vuln* -p 445 metasploitable
```

### Vulnerabilidades SSL/TLS
```bash
nmap --script ssl-enum-ciphers,ssl-heartbleed,ssl-poodle -p 443 metasploitable
```

### Vulnerabilidades en servicios web
```bash
nmap --script http-vuln* -p 80,443,8080 metasploitable
```

---

## 7. Técnicas Avanzadas de Escaneo

### Escaneo con timing (velocidad)
```bash
nmap -T0 metasploitable  # Paranoico (muy lento, evita IDS)
nmap -T1 metasploitable  # Sigiloso
nmap -T2 metasploitable  # Cortés
nmap -T3 metasploitable  # Normal (por defecto)
nmap -T4 metasploitable  # Agresivo (rápido)
nmap -T5 metasploitable  # Insano (muy rápido, puede perder paquetes)
```

### Evasión de firewalls e IDS/IPS

#### Fragmentación de paquetes
```bash
nmap -f metasploitable
```

#### MTU personalizado
```bash
nmap --mtu 24 metasploitable
```

#### Usar decoys (señuelos)
```bash
nmap -D RND:10 metasploitable
nmap -D 192.168.1.5,192.168.1.10,ME metasploitable
```

#### Spoof de dirección MAC
```bash
nmap --spoof-mac 0 metasploitable
```

#### Randomizar orden de hosts
```bash
nmap --randomize-hosts metasploitable
```

#### Escaneo con proxy
```bash
nmap --proxies http://proxy:8080 metasploitable
```

---

## 8. Opciones de Salida y Reportes

### Salida normal (legible)
```bash
nmap -oN /workspace/scan-normal.txt metasploitable
```

### Salida XML (para herramientas como Metasploit)
```bash
nmap -oX /workspace/scan.xml metasploitable
```

### Salida en formato grepable
```bash
nmap -oG /workspace/scan-grep.txt metasploitable
```

### Salida en todos los formatos
```bash
nmap -oA /workspace/scan-completo metasploitable
```

### Salida verbosa (ver progreso en tiempo real)
```bash
nmap -v metasploitable
nmap -vv metasploitable  # Muy verboso
```

---

## 9. Escaneos Completos Recomendados

### Escaneo completo básico
```bash
nmap -sV -sC -O -p- -T4 -oA /workspace/scan-basico metasploitable
```

### Escaneo completo con detección de vulnerabilidades
```bash
nmap -sV -sC --script vuln -p- -T4 -oA /workspace/scan-vuln metasploitable
```

### Escaneo agresivo completo
```bash
nmap -A -p- -T4 --script vuln,exploit -oA /workspace/scan-agresivo metasploitable
```

### Escaneo sigiloso y profundo
```bash
nmap -sS -sV -p- -T2 --script discovery,vuln -oA /workspace/scan-stealth metasploitable
```

### Escaneo específico para Metasploitable
```bash
nmap -sV -sC -p 21,22,23,25,80,110,111,139,143,445,512,513,514,1099,1524,2049,2121,3306,3632,5432,5900,6000,6667,6697,8009,8180,8787 \
  --script vuln,exploit,auth \
  -T4 -oA /workspace/metasploitable-full metasploitable
```

---

## 10. Comandos Especializados por Servicio

### SSH (Puerto 22)
```bash
nmap -p 22 --script ssh-auth-methods,ssh-brute,ssh-hostkey metasploitable
```

### FTP (Puerto 21)
```bash
nmap -p 21 --script ftp-anon,ftp-bounce,ftp-brute,ftp-vsftpd-backdoor metasploitable
```

### Telnet (Puerto 23)
```bash
nmap -p 23 --script telnet-encryption,telnet-ntlm-info metasploitable
```

### SMTP (Puerto 25)
```bash
nmap -p 25 --script smtp-commands,smtp-enum-users,smtp-vuln-cve2010-4344 metasploitable
```

### HTTP/HTTPS (Puertos 80, 443, 8080)
```bash
nmap -p 80,443,8080 --script http-enum,http-vuln*,http-sql-injection,http-shellshock metasploitable
```

### SMB/Samba (Puertos 139, 445)
```bash
nmap -p 139,445 --script smb-enum-shares,smb-enum-users,smb-vuln*,smb-os-discovery metasploitable
```

### MySQL (Puerto 3306)
```bash
nmap -p 3306 --script mysql-enum,mysql-databases,mysql-empty-password,mysql-info metasploitable
```

### PostgreSQL (Puerto 5432)
```bash
nmap -p 5432 --script pgsql-brute,ms-sql-info metasploitable
```

### RPC/NFS (Puertos 111, 2049)
```bash
nmap -p 111,2049 --script rpc-grind,nfs-ls,nfs-showmount,nfs-statfs metasploitable
```

### VNC (Puerto 5900)
```bash
nmap -p 5900 --script vnc-info,realvnc-auth-bypass metasploitable
```

---

## 11. Integración con Metasploit

### Generar archivo XML para importar en Metasploit
```bash
nmap -sV -sC -p- -oX /workspace/metasploit-import.xml metasploitable
```

### Desde msfconsole, importar resultados:
```bash
msfconsole
msf6 > db_status
msf6 > db_import /workspace/metasploit-import.xml
msf6 > hosts
msf6 > services
msf6 > vulns
```

---

## 12. Tips y Mejores Prácticas

### Verificar que nmap está instalado
```bash
nmap --version
```

### Actualizar base de datos de scripts NSE
```bash
nmap --script-updatedb
```

### Ver ayuda de un script específico
```bash
nmap --script-help vuln
nmap --script-help smb-enum-shares
```

### Buscar scripts disponibles
```bash
ls /usr/share/nmap/scripts/ | grep ftp
```

### Ejecutar múltiples scripts
```bash
nmap --script "http-* and not http-brute" metasploitable
```

### Guardar progreso durante escaneos largos
```bash
nmap -p- -T4 --stats-every 30s metasploitable
```

### Reanudar escaneo interrumpido
```bash
nmap --resume /workspace/scan-completo.gnmap
```

---

## 13. Troubleshooting

### Si el escaneo es muy lento
```bash
nmap -T4 --min-rate 1000 metasploitable
```

### Si se pierden paquetes
```bash
nmap --max-retries 2 metasploitable
```

### Si hay problemas de conectividad
```bash
nmap -Pn metasploitable  # Saltar ping inicial
```

### Verificar conectividad básica
```bash
ping -c 3 metasploitable
telnet metasploitable 22
nc -zv metasploitable 22
```

---

## 14. Secuencia de Reconocimiento Recomendada

Para un análisis completo y sistemático del objetivo:

```bash
# 1. Descubrir host activo
nmap -sn metasploitable

# 2. Escaneo rápido de puertos comunes
nmap -F metasploitable

# 3. Escaneo completo de todos los puertos
nmap -p- -T4 metasploitable

# 4. Detección de servicios y versiones en puertos abiertos
nmap -sV -p <puertos_encontrados> metasploitable

# 5. Ejecutar scripts de enumeración y detección de vulnerabilidades
nmap -sC --script vuln -p <puertos_encontrados> metasploitable

# 6. Detección de sistema operativo
nmap -O metasploitable

# 7. Guardar resultados completos
nmap -sV -sC -O --script vuln -p- -T4 -oA /workspace/recon-final metasploitable
```

---

## 15. Referencias y Recursos

### Documentación oficial
- Nmap Official Guide: https://nmap.org/book/
- NSE Script Library: https://nmap.org/nsedoc/

### Scripts útiles por categoría
```bash
# Listar todos los scripts disponibles
ls /usr/share/nmap/scripts/

# Buscar scripts por categoría
grep -r "categories.*vuln" /usr/share/nmap/scripts/*.nse
```

### Categorías de scripts NSE:
- `auth` - Autenticación
- `broadcast` - Descubrimiento por broadcast
- `brute` - Fuerza bruta
- `default` - Scripts por defecto (-sC)
- `discovery` - Descubrimiento de servicios
- `dos` - Denegación de servicio
- `exploit` - Explotación de vulnerabilidades
- `external` - Consultas a servicios externos
- `fuzzer` - Fuzzing
- `intrusive` - Pruebas intrusivas
- `malware` - Detección de malware
- `safe` - Pruebas seguras
- `version` - Detección de versiones
- `vuln` - Detección de vulnerabilidades

---

## Notas Importantes

⚠️ **ADVERTENCIA:** Estos comandos están diseñados ÚNICAMENTE para uso en el laboratorio controlado LAB-SEGURIDAD. El escaneo no autorizado de sistemas es ilegal.

📝 **Recomendación:** Siempre guarda los resultados de tus escaneos en `/workspace` para documentar tu trabajo y análisis.

🔍 **Buenas prácticas:**
- Comienza con escaneos menos intrusivos y aumenta gradualmente
- Documenta todos tus hallazgos
- Analiza los resultados antes de proceder a la explotación
- Utiliza múltiples técnicas para validar resultados

---

**Última actualización:** 2025-10-21
