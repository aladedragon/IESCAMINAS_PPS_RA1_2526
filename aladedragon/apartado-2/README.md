# Apartado 2
## Introducción al script detectar.sh

Este script Bash está pensado para obtener, de forma rápida y con un solo comando, cuatro datos del entorno donde se ejecuta:

 - Dirección MAC del adaptador de red activo.  
 - Sistema operativo y su    versión (incluye una etiqueta que indica si
   se está ejecutando dentro    de WSL 1 o WSL 2 en Windows).
 - Nombre del host (el nombre del    equipo).
 - Usuario que ha lanzado el script.

Todo se muestra en una única línea de salida, separada por |, lo que facilita su lectura o su posterior procesamiento en otras herramientas.

## ¿Por qué funciona en Linux, macOS y WSL?

### Detección de WSL: 
el script inspecciona /proc/version y /proc/sys/kernel/osrelease para saber si está dentro de Windows Subsystem for Linux y, de ser así, indica la versión (WSL 1 o WSL 2).

### Obtención de la MAC:
usa ip link (preferido en Linux/WSL) y, si no está disponible, recurre a ifconfig, que también funciona en macOS.

### Identificación del SO: 
lee /etc/os-release en distribuciones Linux (incluido WSL) y, en macOS, emplea sw_vers.

### Hostname y usuario:
los comandos hostname y whoami son estándar en cualquier sistema Unix‑like.

## Pasos para usar el script

Crear el archivo
Copia el código del script en un archivo llamado detecta.sh (o el nombre que prefieras).

`nano detecta.sh`   # o tu editor favorito

Dar permisos de ejecución

    chmod +x info.sh

Ejecutarlo, Abre una terminal WSL, o una terminal en  Ubuntu, Debian, etc. y ejecuta el script, detectará automáticamente que está dentro de WSL, linux, OsX y añadirá la etiqueta correspondiente. 

    ./info.sh

La salida será algo similar a:

    ┌──(venv)(kali㉿AVCESCIB)-[~]
    └─$ ./detecta.sh
    MAC:  | OS: Kali GNU/Linux 2025.3 (WSL2) | Host: AVCESCIB | Usuario: kali

En un sistema Linux nativo la parte (WSL2) no aparecerá.
En macOS verás algo como macOS 13.6.2.

## Pasos para usar el script en Windows (WSL)

## Desglose del script `info.sh`

A continuación se explica, línea a línea y por bloques funcionales, qué hace cada parte del script.  
El código completo (para referencia) es el siguiente:

    #!/usr/bin/env bash
    # -------------------------------------------------
    # script: info.sh
    # objetivo: mostrar MAC, OS, hostname y usuario
    # compatible con Linux, macOS y WSL (Windows)
    # -------------------------------------------------
    
    # ---------- 1. Detección de entorno ----------
    is_wsl=0
    if grep -qi microsoft /proc/version 2>/dev/null; then
        is_wsl=1
    fi
    
    # ---------- 2. MAC (primer adaptador activo) ----------
    # En WSL la interfaz suele llamarse eth0 o eth1
    mac=$(ip link | awk '/state UP/ && /ether/ {print $2; exit}')
    # Si ip no está disponible (p.ej. en macOS) usamos ifconfig como fallback
    if [[ -z $mac ]]; then
        mac=$(ifconfig | awk '/ether/ && /UP/ {print $2; exit}')
    fi
    
    # ---------- 3. Sistema operativo ----------
    if [[ -f /etc/os-release ]]; then
        # Distribuciones Linux (incluido WSL)
        . /etc/os-release
        os_name="${NAME}"
        os_version="${VERSION_ID}"
        # Añadimos indicación de WSL si corresponde
        if (( is_wsl )); then
            # Detectar versión de WSL (1 vs 2)
            if grep -qEi 'Microsoft|WSL' /proc/version; then
                # WSL2 tiene el kernel 4.19+ y el archivo /proc/sys/kernel/osrelease contiene "microsoft"
                if grep -q microsoft /proc/sys/kernel/osrelease; then
                    wsl_ver="WSL2"
                else
                    wsl_ver="WSL1"
                fi
            else
                wsl_ver="WSL"
            fi
            os="${os_name} ${os_version} (${wsl_ver})"
        else
            os="${os_name} ${os_version}"
        fi
    elif [[ "$(uname)" == "Darwin" ]]; then
        # macOS
        os="macOS $(sw_vers -productVersion)"
    else
        # Otros UNIX genéricos
        os="$(uname -s) $(uname -r)"
    fi
    
    # ---------- 4. Hostname y usuario ----------
    host=$(hostname)
    user=$(whoami)
    
    # ---------- 5. Mensaje único ----------
    echo "MAC: $mac | OS: $os | Host: $host | Usuario: $user"


### 1️⃣ Cabecera y comentarios iniciales

`#!/usr/bin/env bash  # -------------------------------------------------  # script: info.sh  # objetivo: mostrar MAC, OS, hostname y usuario  # compatible con Linux, macOS y WSL (Windows)  # -------------------------------------------------` 

-   **`#!/usr/bin/env bash`** – _shebang_ que indica al sistema que el script debe ejecutarse con Bash, sin importar la ruta exacta del binario.
-   Los comentarios (`# …`) describen brevemente el propósito del script y su compatibilidad. No afectan la ejecución.

----------

### 2️⃣ Detección de entorno WSL


`is_wsl=0  if  grep -qi microsoft /proc/version 2>/dev/null;  then   is_wsl=1  fi` 

-   **`is_wsl`** – variable bandera (0 = no WSL, 1 = WSL).
-   **`grep -qi microsoft /proc/version`** busca la cadena _Microsoft_ (ignorando mayúsculas) dentro de `/proc/version`. Esa cadena está presente en los kernels de WSL, por lo que su presencia indica que el script se está ejecutando dentro de WSL.
-   Redirigimos errores (`2>/dev/null`) para evitar mensajes si el archivo no existe (por ejemplo, en macOS).

----------

### 3️⃣ Obtención de la dirección MAC

`mac=$(ip  link  |  awk  '/state UP/ && /ether/ {print $2; exit}')  if  [[ -z $mac  ]];  then   mac=$(ifconfig  |  awk  '/ether/ && /UP/ {print $2; exit}')  fi` 

-   **`ip link`** – herramienta moderna de Linux que muestra información de interfaces de red.
-   **`awk '/state UP/ && /ether/ {print $2; exit}'`  filtra la primera interfaz que esté **UP** y que tenga una línea con la palabra **_ether_** (donde se muestra la **MAC**). Imprime el segundo campo (la **MAC**) y termina (`exit`).
-   Si `ip` no está disponible (p.ej., en macOS) la variable `mac` queda vacía.
-   `[[ -z $mac ]]` comprueba si está vacía; en ese caso se recurre a **`ifconfig`**, que sigue presente en macOS y en algunas distribuciones más antiguas. El mismo `awk` extrae la MAC.

----------

### 4️⃣ Detección del sistema operativo

`if  [[ -f /etc/os-release ]];  then   . /etc/os-release  os_name="${NAME}"   os_version="${VERSION_ID}"     …
elif  [[  "$(uname)"  ==  "Darwin"  ]];  then   os="macOS $(sw_vers -productVersion)"  else   os="$(uname -s)  $(uname -r)"  fi` 

-   **Linux** – la mayoría de distribuciones modernas incluyen el archivo **`/etc/os-release`** con variables como `NAME` y `VERSION_ID`.
    
    -   `.` (punto) _sourcea_ el archivo, cargando esas variables en el entorno del script.
    -   `os_name` y `os_version` guardan el nombre y la versión.
-   **WSL** – si la bandera `is_wsl` está activada, se añade una etiqueta que indica si es **WSL 1** o **WSL 2**:
    
    -   Se vuelve a inspeccionar `/proc/version` y `/proc/sys/kernel/osrelease`.
    -   En WSL 2 el kernel contiene la palabra _microsoft_ en `osrelease`; de lo contrario se asume WSL 1.
-   **macOS** – `uname` devuelve `Darwin`. En ese caso se usa `sw_vers -productVersion` para obtener la versión de macOS.
    
-   **Otros UNIX** – como último recurso se combina `uname -s` (nombre del kernel) y `uname -r` (versión del kernel).
    

El resultado final se almacena en la variable **`os`**.

----------

### 5️⃣ Obtención del hostname y del usuario

`host=$(hostname)  user=$(whoami)` 

-   **`hostname`** devuelve el nombre del equipo tal como está configurado en el sistema.
-   **`whoami`** muestra el nombre de la cuenta de usuario que está ejecutando el script.

----------

### 6️⃣ Salida única

`echo  "MAC: $mac | OS: $os | Host: $host | Usuario: $user"` 

-   Se construye una cadena con los cuatro valores y se imprime en una sola línea, separada por `|`.
-   Esta forma facilita la lectura humana y también permite que otras herramientas (por ejemplo, `grep`, `awk` o scripts de automatización) procesen la salida de forma estructurada.
