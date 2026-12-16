# 3. ERRONKA – Servicios en Red (SZ) · Guía completa paso a paso

> Contenido generado con ayuda de IA (Claude, Anthropic). Revisa y adapta cada valor a tu montaje real antes de entregar. Esta nota es obligatoria según el PDF de la erronka.

## 0. Datos de red (Grupo B) y valores de ejemplo

| Dato | Valor de ejemplo | ¿Lo tienes? |
|---|---|---|
| Red base (grupo B) | `192.168.20.0/24` dividida con VLSM | Confirmado |
| Subred 1 (Windows, 63 IP) | `192.168.20.0/25` (255.255.255.128), GW `192.168.20.1` en `ether3` | Confirmado |
| Subred 2 (Linux, 13 IP) | `192.168.20.128/28` (255.255.255.240), GW `192.168.20.129` en `ether2` | Confirmado |
| Dominio | `pixitech.eus` | Ver nota |
| SO Raspberry | Raspberry Pi OS (Debian Bookworm) | Confirmar con `cat /etc/os-release` |
| MAC Raspberry | `AA:BB:CC:DD:EE:01` | Capturar (ver 4.1) |
| MAC equipos críticos | `AA:BB:CC:DD:EE:02` y `:03` | Capturar (son las MAC de las **VMs**) |
| Clientes | VMs Windows y Linux en el PC de clase (adaptador en puente) | Confirmado |
| Hipervisor | VirtualBox o VMware | Confirmar |
| Equipos físicos | MikroTik, Raspberry Pi y cables | Confirmado |
| Router | MikroTik hAP lite, RouterOS 6.49.13 (4 puertos: `ether1`–`ether4`) | Confirmado |

**Nota sobre el dominio:** evita `.local`, choca con mDNS/Avahi (en Raspberry Pi OS da problemas de resolución). Usa `.eus`, `.lan` o `.internal`. El PDF habla de `intranet.enpresa.com`; usa el dominio que definisteis en vuestro proyecto.


## 0.1 Cableado físico y aislamiento de la red de clase

MikroTik, Raspberry Pi y cables son **físicos**; los clientes Windows y Linux son **VMs** dentro del PC de clase. Objetivo: que nada de lo configurado afecte a la red del centro ni al PC anfitrión.

### Cableado
| Puerto MikroTik | Qué va ahí | Subred |
|---|---|---|
| `ether1` | **Vacío** al principio. Después, si hace falta Internet, cable hacia la red del centro | WAN |
| `ether2` | Tarjeta de red del PC cuya **VM Linux** va en puente | 2 (192.168.20.128/28) |
| `ether3` | Tarjeta de red del PC cuya **VM Windows** va en puente | 1 (192.168.20.0/25) |
| `ether4` | **Raspberry Pi** (cable directo) | 2 (192.168.20.128/28) |

Un cable equivale a una subred. Si solo hay una tarjeta para el MikroTik, conecta primero la VM Windows a `ether3` y, para probar la Linux, mueve el cable a `ether2` y renueva la IP.

### Reglas de aislamiento (obligatorias)
1. **Ningún puerto LAN del MikroTik (`ether2`, `ether3`, `ether4`) se conecta a la red del centro.** Si hace falta Internet, solo `ether1`, donde el router actúa como cliente DHCP y no reparte nada.
2. **El primer arranque se hace sin ningún cable hacia la red del centro.** La configuración de fábrica del MikroTik ya trae un servidor DHCP en el bridge.
3. **El cable del MikroTik no va a la tarjeta que usa el PC para la red del centro.** Usa una segunda tarjeta (por ejemplo, USB-Ethernet), o deja la Wi-Fi para la red del centro y el cable para el MikroTik.
4. **En el anfitrión, desactiva IPv4 en la tarjeta que va al MikroTik:** Conexiones de red → esa tarjeta → Propiedades → desmarca "Protocolo de Internet versión 4 (TCP/IPv4)". Deja marcado el controlador de puente (VirtualBox: *VirtualBox NDIS6 Bridged Networking Driver*; VMware: *VMware Bridge Protocol*). Así el PC no coge IP, gateway ni DNS del MikroTik y las VMs siguen funcionando.
5. **En las VMs, adaptador en modo Puente (Bridged), nunca NAT**, vinculado de forma explícita a esa tarjeta:
   - VirtualBox: Red → Adaptador 1 → Conectado a: Adaptador puente → Nombre: la tarjeta USB-Ethernet.
   - VMware: Virtual Network Editor → VMnet0 → Bridged to: la tarjeta concreta (no "Automatic", que puede elegir la de la red del centro).
   - No pongas el puente sobre la Wi-Fi.
6. **MAC fija en cada VM** (VirtualBox: Red → Avanzadas → Dirección MAC), para que la reserva DHCP no se rompa si clonas la máquina. La reserva usa la MAC de la VM, no la del PC.
7. **Instala los paquetes de la Raspberry antes de conectarla al MikroTik** (ver apartado 4), porque el MikroTik aislado no da Internet.

### Orden de conexión
1. Conecta solo la VM Windows a `ether3` y configura el MikroTik hasta el DHCP (apartado 3).
2. Conecta la Raspberry a `ether4`, comprueba que coge `192.168.20.130` y configura DNS, NGINX y FTP (apartado 4).
3. Prueba todo desde la VM Windows (apartado 5).
4. Al final, prueba la VM Linux en `ether2`.

### Comprobación de aislamiento
En el MikroTik, antes de conectar nada a la red del centro:
```routeros
/ip dhcp-server print
/interface bridge port print
```
Solo deben aparecer `dhcp-lan1` y `dhcp-lan2`, cada uno sobre su bridge, y `ether1` no debe estar en ningún bridge. En el anfitrión, `ipconfig` no debe mostrar ninguna IP `192.168.20.x` en la tarjeta del MikroTik.

---

## 1. Revisión de topología y esquema de red

### Cálculo VLSM (revisado, es correcto)
| | Subred 1 (Windows) | Subred 2 (Linux) |
|---|---|---|
| Necesita | 63 IP | 13 IP |
| Bits de host | 2⁷ − 2 = 126 (2⁶ − 2 = 62 no llega) | 2⁴ − 2 = 14 (2³ − 2 = 6 no llega) |
| Máscara | /25 = 255.255.255.128 | /28 = 255.255.255.240 |
| Red | 192.168.20.0 | 192.168.20.128 |
| Rango útil | .1 – .126 | .129 – .142 |
| Broadcast | 192.168.20.127 | 192.168.20.143 |
| Gateway (MikroTik) | 192.168.20.1 (`ether3`) | 192.168.20.129 (`ether2`) |

Se asigna primero la subred grande y la pequeña empieza donde acaba la primera (.128). Las dos redes no se solapan, aunque compartan el prefijo 192.168.20.x, porque cada una tiene su propia máscara.

### Veredicto sobre la topología
Tiene sentido, con estos ajustes:

1. **La Raspberry (Linux) va en la Subred 2 (/28).** `ether4` se une al mismo bridge que `ether2` (`lan2`). Así el servidor comparte segmento con los equipos Linux y los clientes Windows lo alcanzan por routing del MikroTik. *Supuesto: Windows = Subred 1 y Linux = Subred 2, como en vuestra tabla. El cliente Windows 10 de pruebas en la Subred 1 demuestra además el routing entre subredes.*
2. **La Subred 2 está justa:** 14 IP útiles = 1 gateway + 13 hosts. Se reparten así: Pi (1), equipo crítico (1), rango dinámico (10) y 1 libre. No cabe nada más.
3. **`ether1` = WAN** para los `apt install`. Instala todo antes de la defensa; el DNS local no depende de Internet.
4. Sin VLANs: no las pide el enunciado.
5. **Los clientes son VMs en modo puente:** cada VM aparece en la red con su propia MAC, como un equipo más. El cableado físico y las reglas para no afectar a la red del centro están en el apartado 0.1.

### Esquema (ASCII)
```
                    Internet
                       |
                   [ether1 WAN]
              +------------------+
              |  MikroTik (RB)   |  DHCP x2 + NAT + routing
              +--+----+----+-----+
          ether3 -+    |    +- ether2 / ether4

 lan1 192.168.20.0/25          lan2 192.168.20.128/28
 GW 192.168.20.1 (ether3)         GW 192.168.20.129 (ether2 + ether4)
        |                              |               |
   [Switch Windows]               [Switch Linux]  [Raspberry Pi]
   PCs Windows (+ cliente W10)    PCs Linux       192.168.20.130
                                                  DNS+NGINX+FTP+SSH
```

### Esquema (Mermaid)
```mermaid
graph TD
  NET((Internet)) --- E1[ether1 WAN]
  E1 --- MK[MikroTik<br/>DHCP + NAT]
  MK ---|ether3 lan1 .1/25| SWW[Switch Windows<br/>192.168.20.0/25]
  MK ---|ether2 lan2 .129/28| SWL[Switch Linux<br/>192.168.20.128/28]
  MK ---|ether4 lan2| RPI[Raspberry Pi<br/>192.168.20.130]
  SWW --- W[PCs Windows + cliente W10]
  SWL --- L[PCs Linux]
```

---

## 2. Mapa IP

| Dispositivo | Subred | IP | Método | Observación |
|---|---|---|---|---|
| MikroTik lan1 (`ether3`) | 1 /25 | 192.168.20.1 | Estática | Gateway Subred 1 |
| MikroTik lan2 (`ether2`) | 2 /28 | 192.168.20.129 | Estática | Gateway Subred 2 |
| **Raspberry Pi** (`ether4`) | 2 /28 | **192.168.20.130** | **Reserva DHCP por MAC** | DNS, NGINX, FTP, SSH |
| PC Windows "crítico" | 1 /25 | 192.168.20.10 | **Reserva DHCP por MAC** | Dispositivo crítico |
| PC Linux "crítico" | 2 /28 | 192.168.20.131 | **Reserva DHCP por MAC** | Dispositivo crítico |
| Resto de PCs Windows | 1 /25 | 192.168.20.100–.120 | **Rango dinámico** | Puestos cliente |
| Resto de PCs Linux | 2 /28 | 192.168.20.132–.141 | **Rango dinámico** | Puestos cliente |
| Libre (reserva futura) | 2 /28 | 192.168.20.142 | — | Último host útil |

**Parámetros DHCP entregados:** gateway de cada subred · **DNS = 192.168.20.130 (solo la Raspberry)** · dominio `pixitech.eus` · lease 8 h · máscara /25 y /28 respectivamente.

**Por qué un solo DNS:** si añades un DNS secundario público o el del router, Windows lo usa de forma intermitente y falla la resolución de nombres internos. La Raspberry ya reenvía lo externo con `forwarders`.

**Por qué ambos DHCP en el MikroTik:** el enunciado lo permite; es más simple, está disponible antes que la Raspberry y evita que el servidor que da IP dependa de su propia IP.

### Clientes Windows y Linux (bezeroak): IP por DHCP
Los clientes Windows y Linux (las VMs) **no llevan IP fija**: la reciben por DHCP del MikroTik, del rango dinámico de su subred. Solo la Raspberry y los equipos "críticos" tienen reserva por MAC.

| Cliente | Subred | Recibe IP del rango | Máscara | Gateway | DNS |
|---|---|---|---|---|---|
| Windows | 1 | 192.168.20.100 – .120 | 255.255.255.128 (/25) | 192.168.20.1 | 192.168.20.130 |
| Linux | 2 | 192.168.20.132 – .141 | 255.255.255.240 (/28) | 192.168.20.129 | 192.168.20.130 |

Si la VM es la del equipo "crítico", recibe su IP reservada (192.168.20.10 en Windows, 192.168.20.131 en Linux).

**Windows:** Panel de control → Centro de redes → Cambiar configuración del adaptador → Propiedades → Protocolo de Internet versión 4 → marca *Obtener una dirección IP automáticamente* y *Obtener la dirección del servidor DNS automáticamente*. Después:
```
ipconfig /release
ipconfig /renew
ipconfig /all
```
Debe verse una IP del rango .100–.120, máscara /25, gateway 192.168.20.1 y DNS 192.168.20.130.

**Linux:** con NetworkManager (por defecto) la conexión ya pide DHCP. Comprueba:
```bash
nmcli con show
nmcli dev show | grep -E 'IP4.ADDRESS|IP4.GATEWAY|IP4.DNS'
ip -br a
ip route
```
Si no coge IP: `sudo nmcli con up "NOMBRE_CONEXION"` o `sudo dhclient -v`. Debe verse una IP del rango .132–.141, máscara /28, gateway 192.168.20.129 y DNS 192.168.20.130.

**No hagas** IP fija en los clientes, DNS manual ni entradas en `hosts`: lo que se demuestra es que todo llega por DHCP. Si es una VM, adaptador en puente y MAC fija (apartado 0.1).

### Registros DNS (para el mapa)
| Nombre | Tipo | Destino |
|---|---|---|
| pixitech.eus | A | 192.168.20.130 |
| ns1.pixitech.eus | A | 192.168.20.130 |
| pi.pixitech.eus | A | 192.168.20.130 |
| router.pixitech.eus | A | 192.168.20.129 |
| www.pixitech.eus | CNAME | pi |
| intranet.pixitech.eus | CNAME | pi |
| phpmyadmin.pixitech.eus | CNAME | pi |
| ftp.pixitech.eus | CNAME | pi |
| ssh.pixitech.eus | CNAME | pi |
| 130.20.168.192.in-addr.arpa | PTR | pi.pixitech.eus |

Los "3 subdominios" de la web son `www`, `intranet` y `phpmyadmin`, que coinciden con los 3 virtual hosts de NGINX.

---

## 3. MikroTik desde cero (RouterOS 7)

### 3.1 Acceso inicial
> El router es un hAP lite con RouterOS 6.49 (no v7). Los comandos de esta guía valen igual. Deja `wlan1` desactivado para que no emita Wi-Fi.

Hazlo desde la **VM Windows conectada a `ether3`**, sin ningún cable hacia la red del centro (ver 0.1). Abre Winbox **dentro de la VM** y entra por MAC (pestaña Neighbors). Con la configuración de fábrica el router responde en `192.168.88.1` (`ssh admin@192.168.88.1`), pero esa configuración ya reparte DHCP por el bridge: por eso no debe estar nunca conectada a la red del centro.

Para partir de limpio de verdad:
```routeros
/system reset-configuration no-defaults=yes skip-backup=yes
```
El router reinicia y queda **sin IP**. Vuelve a entrar por **Winbox → Neighbors → MAC**. Todo lo siguiente se puede pegar en `New Terminal`.

**Safe Mode:** mientras cambias IPs y bridges, activa el botón **Safe Mode** de Winbox (arriba a la izquierda; en el terminal, `Ctrl+X`). Si pierdes la conexión, el router revierte los cambios solo. Al terminar y comprobar que todo funciona, desactívalo para guardarlos.

Cuando acabes cada bloque grande, guarda una copia: `/system backup save name=antes` y `/export file=antes`.

### 3.2 Identidad y contraseña
```routeros
/system identity set name=MK-SMR
/user set admin password="CambiaEstaClave!"
```

### 3.3 Bridges y puertos
```routeros
/interface bridge
add name=lan1 comment="Subred 1 - Windows /25"
add name=lan2 comment="Subred 2 - Linux + Raspberry /28"

/interface bridge port
add bridge=lan1 interface=ether3
add bridge=lan2 interface=ether2
add bridge=lan2 interface=ether4
```

### 3.4 Direcciones IP (¡cuidado con las máscaras!)
```routeros
/ip address
add address=192.168.20.1/25   interface=lan1 comment="GW Subred 1 (Windows)"
add address=192.168.20.129/28 interface=lan2 comment="GW Subred 2 (Linux)"
```

### 3.5 WAN, NAT y DNS del router
```routeros
/ip dhcp-client add interface=ether1 disabled=no comment="WAN"
/ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade
/ip dns set allow-remote-requests=yes servers=1.1.1.1,8.8.8.8
```
(Si tu uplink no es DHCP, configura IP/gateway estáticos en `ether1`.)

### 3.6 Firewall mínimo
```routeros
/ip firewall filter
add chain=input connection-state=established,related action=accept
add chain=input connection-state=invalid action=drop
add chain=input in-interface=ether1 action=drop comment="Bloquear acceso al router desde WAN"
add chain=forward connection-state=invalid action=drop
```
Entre las dos subredes el tráfico queda permitido (requisito: conectividad entre clientes y servidor).

### 3.7 DHCP para las dos subredes
```routeros
/ip pool
add name=pool-lan1 ranges=192.168.20.100-192.168.20.120
add name=pool-lan2 ranges=192.168.20.132-192.168.20.141

/ip dhcp-server
add name=dhcp-lan1 interface=lan1 address-pool=pool-lan1 lease-time=8h disabled=no
add name=dhcp-lan2 interface=lan2 address-pool=pool-lan2 lease-time=8h disabled=no

/ip dhcp-server network
add address=192.168.20.0/25   gateway=192.168.20.1   dns-server=192.168.20.130 domain=pixitech.eus
add address=192.168.20.128/28 gateway=192.168.20.129 dns-server=192.168.20.130 domain=pixitech.eus
```

### 3.8 Reservas por MAC
Reemplaza las MAC por las reales. Hay dos formas:

**a) Capturar y convertir (recomendada):** conecta cada equipo, deja que coja IP del rango y luego:
```routeros
/ip dhcp-server lease print
/ip dhcp-server lease make-static numbers=0
```
Después edita la dirección al valor deseado y borra el lease dinámico antiguo.

**b) Manual:**
```routeros
/ip dhcp-server lease
add server=dhcp-lan2 mac-address=AA:BB:CC:DD:EE:01 address=192.168.20.130 comment="Raspberry Pi"
add server=dhcp-lan1 mac-address=AA:BB:CC:DD:EE:02 address=192.168.20.10  comment="PC Windows critico"
add server=dhcp-lan2 mac-address=AA:BB:CC:DD:EE:03 address=192.168.20.131 comment="PC Linux critico"
```
Todas las reservas quedan fuera de los pools, así que no hay conflicto con el reparto dinámico.

### 3.9 Verificación en el MikroTik
```routeros
/ip address print
/ip dhcp-server print
/ip dhcp-server lease print
/ping 192.168.20.130
/export file=mk-smr-config
```
`/export` genera un `.rsc` que puedes adjuntar como anexo y sirve de copia de seguridad.

### 3.10 Comprobación de aislamiento
Los DHCP solo existen en los bridges internos, así que el MikroTik no reparte direcciones por `ether1`:
```routeros
/ip dhcp-server print
/interface bridge port print
```
Debe salir `dhcp-lan1` sobre `lan1` y `dhcp-lan2` sobre `lan2`, y `ether1` no debe aparecer en ningún bridge.

---

## 4. Raspberry Pi: red, SSH, DNS, NGINX y FTP

> **Orden importante:** el MikroTik aislado no da Internet. Ejecuta los `apt install` de 4.2, 4.3 y 4.4 con la Pi conectada a Internet (red del centro por cable o por su Wi-Fi) **antes** de pasarla a `ether4`. Después solo tendrás que copiar los ficheros de configuración. Una vez en `ether4`, el DNS local y los servicios no necesitan Internet.

### 4.1 Red (IP por reserva DHCP) y SSH
```bash
ip -br link show eth0        # apunta la MAC para la reserva del MikroTik
hostnamectl set-hostname pi
sudo systemctl enable --now ssh
ip -br a                     # debe verse 192.168.20.130/28
```
Con Raspberry Pi OS Bookworm la red usa NetworkManager y por defecto pide DHCP: **no toques nada**. La reserva en el MikroTik se encarga de darle siempre `192.168.20.130`.

Para que el servidor resuelva con su propio DNS tras instalar Bind (4.2):
```bash
nmcli con show                                    # nombre de la conexion, p. ej. "Wired connection 1"
sudo nmcli con mod "Wired connection 1" ipv4.dns 127.0.0.1 ipv4.ignore-auto-dns yes
sudo nmcli con up "Wired connection 1"
```

**PuTTY desde Windows:** Host `ssh.pixitech.eus` (o la IP la primera vez), puerto 22, tipo SSH.

### 4.2 DNS con Bind9
```bash
sudo apt update
sudo apt install -y bind9 bind9-utils dnsutils
```

`/etc/bind/named.conf.options`:
```
options {
    directory "/var/cache/bind";
    listen-on { 127.0.0.1; 192.168.20.130; };
    listen-on-v6 { none; };
    allow-query { 127.0.0.1; 192.168.20.0/24; };   # cubre las dos subredes (/25 y /28)
    recursion yes;
    allow-recursion { 127.0.0.1; 192.168.20.0/24; };
    forwarders { 1.1.1.1; 8.8.8.8; };
    dnssec-validation auto;
};
```

`/etc/bind/named.conf.local`:
```
zone "pixitech.eus" {
    type master;
    file "/etc/bind/db.pixitech.eus";
};

zone "20.168.192.in-addr.arpa" {
    type master;
    file "/etc/bind/db.192.168.20";
};
```

`/etc/bind/db.pixitech.eus`:
```
$TTL 86400
@   IN  SOA ns1.pixitech.eus. admin.pixitech.eus. (
            2026121501  ; serial (AAAAMMDDNN) - súbelo en cada cambio
            3600        ; refresh
            1800        ; retry
            604800      ; expire
            86400 )     ; negative cache TTL

; Servidores de nombres
@        IN  NS   ns1.pixitech.eus.

; Registros A
@        IN  A    192.168.20.130
ns1      IN  A    192.168.20.130
pi       IN  A    192.168.20.130
router   IN  A    192.168.20.129

; Alias CNAME (servicios)
www         IN  CNAME  pi.pixitech.eus.
intranet    IN  CNAME  pi.pixitech.eus.
phpmyadmin  IN  CNAME  pi.pixitech.eus.
ftp         IN  CNAME  pi.pixitech.eus.
ssh         IN  CNAME  pi.pixitech.eus.

; (opcional) TXT descriptivo
@        IN  TXT  "Erronka 3 - SMR"
```

`/etc/bind/db.192.168.20` (zona inversa):
```
$TTL 86400
@   IN  SOA ns1.pixitech.eus. admin.pixitech.eus. (
            2026121501 3600 1800 604800 86400 )
@   IN  NS   ns1.pixitech.eus.
130 IN  PTR  pi.pixitech.eus.
129 IN  PTR  router.pixitech.eus.
```

Fuerza IPv4 y arranca:
```bash
sudo sed -i 's/^OPTIONS=.*/OPTIONS="-u bind -4"/' /etc/default/named
sudo named-checkconf
sudo named-checkzone pixitech.eus /etc/bind/db.pixitech.eus
sudo named-checkzone 20.168.192.in-addr.arpa /etc/bind/db.192.168.20
sudo systemctl restart named && sudo systemctl enable named
dig @127.0.0.1 www.pixitech.eus +short
dig @127.0.0.1 -x 192.168.20.130 +short
```

**Tipos de registro (para la defensa):**
- **SOA**: autoridad de la zona (servidor primario, contacto, serial y temporizadores).
- **NS**: servidor de nombres autoritativo de la zona.
- **A**: nombre → IPv4.
- **CNAME**: alias a otro nombre (si la IP del Pi cambia, solo tocas un registro A).
- **PTR**: IP → nombre (zona inversa).
- **TXT**: texto libre (SPF, verificaciones...).
- **MX**: correo (no usado aquí; lo mencionas por si te lo preguntan).

### 4.3 NGINX + PHP + MariaDB + phpMyAdmin
```bash
sudo apt install -y nginx php-fpm php-mysql php-mbstring php-xml mariadb-server apache2-utils
sudo apt install -y phpmyadmin
```
En el asistente de phpMyAdmin: **no** marques apache2/lighttpd (pulsa Tab/Enter sin seleccionar), y acepta configurar la base con `dbconfig-common` si pregunta.

Averigua la versión del socket PHP:
```bash
ls /run/php/          # p. ej. php8.2-fpm.sock (Bookworm) o php8.4-fpm.sock (Trixie)
```
Usa ese nombre en los bloques de abajo.

**Estructura web y permisos** (compartida con FTP, ver 4.4):
```bash
sudo mkdir -p /var/www/publica /var/www/intranet
echo "<h1>Web publica - pixitech.eus</h1>" | sudo tee /var/www/publica/index.html
echo "<h1>Intranet privada</h1>"            | sudo tee /var/www/intranet/index.html
```
Los permisos finales se ajustan en 4.4.

**Usuario/contraseña de la intranet:**
```bash
sudo htpasswd -c /etc/nginx/.htpasswd-intranet empleado
sudo chmod 640 /etc/nginx/.htpasswd-intranet
sudo chown root:www-data /etc/nginx/.htpasswd-intranet
```

**Site 1 – `/etc/nginx/sites-available/publica`**
```nginx
server {
    listen 80;
    server_name pixitech.eus www.pixitech.eus;
    root /var/www/publica;
    index index.html index.php;

    location / { try_files $uri $uri/ =404; }
    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.2-fpm.sock;
    }
}
```

**Site 2 – `/etc/nginx/sites-available/intranet`**
```nginx
server {
    listen 80;
    server_name intranet.pixitech.eus;
    root /var/www/intranet;
    index index.html index.php;

    auth_basic "Intranet privada";
    auth_basic_user_file /etc/nginx/.htpasswd-intranet;

    location / { try_files $uri $uri/ =404; }
    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.2-fpm.sock;
    }
}
```

**Site 3 – `/etc/nginx/sites-available/phpmyadmin`**
```nginx
server {
    listen 80;
    server_name phpmyadmin.pixitech.eus;
    root /usr/share/phpmyadmin;
    index index.php;

    location / { try_files $uri $uri/ =404; }
    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.2-fpm.sock;
    }
}
```

Activar y probar:
```bash
sudo ln -s /etc/nginx/sites-available/{publica,intranet,phpmyadmin} /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx
curl -I -H "Host: intranet.pixitech.eus" http://127.0.0.1    # debe devolver 401
curl -I -u empleado:CLAVE -H "Host: intranet.pixitech.eus" http://127.0.0.1   # 200
```

**Usuario de MariaDB para phpMyAdmin** (mejor que usar root):
```bash
sudo mariadb -e "CREATE USER 'admin_db'@'localhost' IDENTIFIED BY 'ClaveSegura1!'; GRANT ALL ON *.* TO 'admin_db'@'localhost' WITH GRANT OPTION; FLUSH PRIVILEGES;"
```
> Esto es la capa de la parte APOF; aquí solo necesitas que phpMyAdmin cargue por `phpmyadmin.pixitech.eus`.

### 4.4 FTP aislado (vsftpd)
```bash
sudo apt install -y vsftpd
sudo adduser --home /var/www --no-create-home --shell /usr/sbin/nologin --gecos "" webftp
grep -qx /usr/sbin/nologin /etc/shells || echo /usr/sbin/nologin | sudo tee -a /etc/shells
echo webftp | sudo tee /etc/vsftpd.userlist
```

**Permisos** (clave del aislamiento): la raíz de la jaula `/var/www` debe ser de **root y no escribible**; el usuario escribe solo en las subcarpetas.
```bash
sudo chown root:root /var/www && sudo chmod 755 /var/www
sudo chown -R webftp:webftp /var/www/publica /var/www/intranet
sudo find /var/www/publica /var/www/intranet -type d -exec chmod 755 {} \;
sudo find /var/www/publica /var/www/intranet -type f -exec chmod 644 {} \;
```
NGINX (usuario `www-data`) lee gracias al permiso "otros" (755/644).

`/etc/vsftpd.conf` (sustituye el contenido útil por esto):
```
listen=YES
listen_ipv6=NO
anonymous_enable=NO
local_enable=YES
write_enable=YES
local_umask=022
dirmessage_enable=YES
use_localtime=YES
xferlog_enable=YES
connect_from_port_20=YES

chroot_local_user=YES
allow_writeable_chroot=NO
secure_chroot_dir=/var/run/vsftpd/empty

pam_service_name=vsftpd
userlist_enable=YES
userlist_file=/etc/vsftpd.userlist
userlist_deny=NO

pasv_enable=YES
pasv_min_port=40000
pasv_max_port=40100
```
```bash
sudo systemctl restart vsftpd && sudo systemctl enable vsftpd
```
Prueba: con FileZilla/WinSCP (modo FTP, **sin cifrado**) a `ftp.pixitech.eus`, usuario `webftp`. Al conectar verás solo `publica` e `intranet`, sin poder subir a `/`.

Limitación a mencionar en la defensa: FTP plano envía la contraseña sin cifrar. En producción usarías **FTPS** (`ssl_enable=YES`) o **SFTP** sobre SSH.

### 4.5 Firewall en la Raspberry (opcional pero recomendable)
```bash
sudo apt install -y ufw
sudo ufw allow 22/tcp && sudo ufw allow 53 && sudo ufw allow 80/tcp
sudo ufw allow 21/tcp && sudo ufw allow 40000:40100/tcp
sudo ufw enable
```
Haz esto **al final** y comprueba SSH desde otra ventana antes de cerrar la actual.

---

## 5. Pruebas y checklist de verificación (desde el cliente Windows 10)

### 5.1 Preparación
Comprueba antes que la VM Windows está en modo **puente** sobre la tarjeta que va al MikroTik (ver 0.1).

1. `ipconfig /release` y `ipconfig /renew` → comprueba que coge IP del rango (o la reservada).
2. `ipconfig /all` → **DNS server = 192.168.20.130**.
3. Confirma que `C:\Windows\System32\drivers\etc\hosts` **no** tiene entradas tuyas.
4. `ipconfig /flushdns`.

### 5.2 Pruebas
| # | Prueba | Comando / acción | Resultado esperado |
|---|---|---|---|
| 1 | Gateway | `ping 192.168.20.1` (Subred 1) | Responde |
| 2 | Servidor | `ping 192.168.20.130` | Responde desde Subred 1 (routing) y desde Subred 2 |
| 3 | DNS dominio | `nslookup pixitech.eus` | 192.168.20.130 |
| 4 | DNS CNAME | `nslookup intranet.pixitech.eus` | Alias → pi → IP |
| 5 | DNS inverso | `nslookup 192.168.20.130` | pi.pixitech.eus |
| 6 | Resolución externa | `nslookup google.com` | Responde (forwarders) |
| 7 | Web pública | `http://www.pixitech.eus` | Carga |
| 8 | Intranet | `http://intranet.pixitech.eus` | Pide usuario/contraseña |
| 9 | phpMyAdmin | `http://phpmyadmin.pixitech.eus` | Pantalla de login |
| 10 | FTP | FileZilla a `ftp.pixitech.eus` | Solo ve `publica`/`intranet` |
| 11 | Edición vía FTP | Subir/editar `index.html` → F5 en el navegador | Cambio visible |
| 12 | SSH | PuTTY a `ssh.pixitech.eus` | Login correcto |
| 13 | Reserva | Reiniciar la Raspberry | Mantiene `192.168.20.130` |
| 14 | Cliente Linux (Subred 2) | Repetir 3, 7 y 8 desde un PC Linux | Funciona (mismo segmento que la Pi) |

### 5.3 Checklist oficial (marca antes de entregar)
- [ ] Esquema de subredes (2 subredes, conectividad cliente–servidor)
- [ ] DHCP operativo en ambas subredes
- [ ] Rangos dinámicos + reservas por MAC (Raspberry y críticos)
- [ ] Clientes Windows y Linux reciben IP por DHCP (rango dinámico), sin IP fija
- [ ] DNS: dominio + 3 subdominios web
- [ ] DNS: intranet, FTP y SSH
- [ ] Clientes reciben DNS de la Raspberry por DHCP y resuelven sin `hosts`
- [ ] NGINX con 3 virtual hosts
- [ ] Autenticación en intranet
- [ ] FTP operativo y enjaulado
- [ ] Documentación técnica (mapa IP, mapa de red, guías)
- [ ] Videotutorial (ZoomIt + ShotCut)

---

## 6. Entregables, vídeo y defensa

### 6.1 Documentación a entregar (21 dic, 14:15, Moodle)
Estructura sugerida del PDF:
1. Introducción y objetivos
2. Esquema de red, cableado físico y mapa IP (secciones 0.1, 1 y 2 de esta guía, con capturas)
3. Guía de instalación y configuración del MikroTik (3)
4. Guía de instalación, configuración y uso de la Raspberry (4.1, 4.2, 4.5)
5. Guía de instalación y configuración del servidor web NGINX (4.3) y FTP (4.4)
6. Pruebas de verificación con capturas (5)
7. Anexos: `mk-smr-config.rsc`, ficheros de zona, bloques de NGINX, `vsftpd.conf`
8. Nota de uso de IA y fuentes

Incluye también la **presentación** de defensa (pptx/odp/pdf). Captura pantallas de cada comando importante: `/ip dhcp-server lease print`, `named-checkzone`, `nginx -t`, la ventana de login de la intranet, FileZilla, PuTTY.

### 6.2 Guion del videotutorial (ZoomIt + ShotCut) ~6–8 min
1. **Intro (20 s)**: qué se va a mostrar y esquema de red.
2. **MikroTik (1 min)**: `/ip dhcp-server lease print` mostrando rango y reservas.
3. **DNS (1:30)**: ficheros de zona, `named-checkzone`, `dig`.
4. **NGINX (1:30)**: los 3 `server {}`, `auth_basic`, `nginx -t`, `reload`.
5. **Cliente Windows (2 min)**: `ipconfig /all` (DNS), `nslookup`, navegador a los 3 sitios, login de intranet.
6. **FTP (1:30)**: conectar con FileZilla, subir un cambio y refrescar la web; mostrar que no se puede salir de `/var/www`.
7. **PuTTY (30 s)**: conexión por `ssh.pixitech.eus`.
8. **Cierre (15 s)**.

Consejos de grabación: ZoomIt (Ctrl+2 para dibujar, Ctrl+1 para zoom) para destacar comandos; narra en directo o añade voz en ShotCut; exporta a MP4 (compatible con VLC).

### 6.3 Chuleta de defensa (mín. 15 min)

**Distribución del tiempo**
| Min | Contenido |
|---|---|
| 0–2 | Contexto y esquema de red |
| 2–5 | MikroTik: bridges, IPs, NAT, DHCP, reservas |
| 5–8 | DNS: zonas, tipos de registro |
| 8–11 | NGINX (3 sites), autenticación |
| 11–13 | FTP enjaulado |
| 13–15+ | **Demo en vivo** desde el cliente |
| Resto | Preguntas individuales |

**Preguntas típicas y respuestas cortas**
1. *¿Por qué la Raspberry tiene reserva y no rango?* Es un servidor: los clientes y el DNS dependen de que su IP no cambie.
2. *¿Qué pasa si el DHCP no reparte DNS?* Los clientes no resolverían nombres internos; por eso la opción `dns-server` está en el `dhcp-server network`.
3. *¿Diferencia entre A y CNAME?* A apunta a IP; CNAME a otro nombre. Con CNAME, cambiar la IP del Pi implica tocar un solo registro.
4. *¿Para qué sirve la zona inversa?* Resolver IP→nombre (PTR); útil en logs y diagnóstico.
5. *¿Cómo distingue NGINX los 3 sites con una sola IP?* Por la cabecera `Host` y `server_name` (virtual hosts por nombre).
6. *¿Cómo funciona `auth_basic`?* Pide usuario/contraseña; las credenciales viajan en Base64 (no cifradas) → en producción HTTPS.
7. *¿Cómo está enjaulado el FTP?* `chroot_local_user=YES`; la raíz `/var/www` es de root y no escribible; solo hay escritura en `publica` e `intranet`.
8. *¿Por qué `allow_writeable_chroot=NO`?* vsftpd rechaza jaulas escribibles por seguridad; se evita con subcarpetas.
9. *¿Qué es el serial del SOA?* Versión de la zona; hay que incrementarlo en cada cambio.
10. *¿Qué hace `masquerade`?* NAT de origen: las subredes privadas salen a Internet con la IP de `ether1`.
11. *¿Cómo se comunican las dos subredes?* El MikroTik enruta entre `lan1` y `lan2`; no hay reglas que lo bloqueen.
12. *¿Qué pasa si falla la Raspberry?* Se pierde DNS y web; el DHCP sigue funcionando (por eso va en el MikroTik).
13. *¿Cómo verificas que no usas `/etc/hosts`?* Fichero `hosts` limpio + `nslookup` contra el DNS de la Pi.
14. *¿Por qué no `.local`?* Choca con mDNS.
15. *¿Cómo mejorarías la seguridad?* HTTPS con certificados, FTPS/SFTP, `ufw`, fail2ban, claves SSH.
16. *¿Cómo calculasteis las subredes?* VLSM: primero la mayor (63 IP → 2⁷−2 = 126 → /25, red 192.168.20.0) y luego la pequeña desde .128 (13 IP → 2⁴−2 = 14 → /28, red 192.168.20.128). Se resta 2 por la dirección de red y la de broadcast.
17. *¿Se solapan las subredes aunque estén en 192.168.20.x?* No: .0–.127 y .128–.143 son bloques distintos por la máscara.
18. *¿Por qué la Raspberry está en la Subred 2 (/28)?* Es Linux, comparte segmento con el resto de equipos Linux, y la Subred 1 la alcanza por routing del MikroTik.
19. *¿Cómo evitasteis afectar a la red del centro?* El DHCP del MikroTik solo corre en los bridges internos, `ether1` no está en ningún bridge, ningún puerto LAN se conecta a la red del centro y la tarjeta del anfitrión que va al MikroTik tiene IPv4 desactivado.
20. *¿Por qué las VMs van en modo puente y no NAT?* Con puente cada VM aparece en la red con su propia MAC y recibe el DHCP del MikroTik, lo que permite la reserva por MAC; con NAT quedaría oculta detrás del PC anfitrión.
21. *¿Cómo obtienen la IP los clientes Windows y Linux?* Por DHCP del MikroTik, del rango dinámico de su subred (.100–.120 en Windows, .132–.141 en Linux), junto con máscara, gateway y el DNS de la Raspberry. Solo la Raspberry y los equipos críticos tienen reserva por MAC.

**Orden de la demo en vivo** (ensáyalo dos veces):
`ipconfig /all` → `nslookup intranet.pixitech.eus` → navegar a `www` → intranet (login) → phpMyAdmin → FileZilla: editar `index.html` → refrescar → PuTTY.

---

## 7. Datos que aún necesito de ti
1. Las **MAC** de la Raspberry y de los equipos críticos (hasta entonces uso `AA:BB:CC:DD:EE:0x`).
2. El **dominio** definitivo (uso `pixitech.eus` como ejemplo).
3. Confirmar que la **Raspberry va en la Subred 2 (Linux, /28)** y que el cliente Windows 10 de pruebas está en la Subred 1.
4. Modelo exacto del **MikroTik** y si hay switches en cada subred.
5. SO exacto de la Raspberry (`cat /etc/os-release`) para ajustar la versión de PHP.
6. Qué dispositivos consideráis "críticos".
7. Cuántos **PCs físicos** vais a usar y cuántas tarjetas de red tiene cada uno (para cerrar qué cable va a cada puerto).
8. Qué **hipervisor** usáis (VirtualBox o VMware) para ajustar los pasos del adaptador en puente.

## 8. Plan hasta la defensa (hoy 16 → defensa 18, 8:15–11:00)
- **Hoy (16):** MikroTik + DHCP + reservas, Pi con IP y SSH, DNS.
- **17:** NGINX (3 sites) + FTP, pruebas del apartado 5, ensayo de la demo, capturas y grabación del vídeo.
- **18:** defensa. **19–21:** documentación final y entrega (21 dic, 14:15, Moodle).
