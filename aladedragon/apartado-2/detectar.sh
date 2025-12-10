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
