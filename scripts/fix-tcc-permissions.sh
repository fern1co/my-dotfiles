#!/usr/bin/env bash

# fix-tcc-permissions.sh
# Script para limpiar entradas TCC viejas de yabai y skhd después de darwin-rebuild
# Uso: ./scripts/fix-tcc-permissions.sh

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}TCC Permissions Cleanup Script${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Verificar que se ejecuta como usuario (no root)
if [ "$EUID" -eq 0 ]; then
    echo -e "${RED}❌ No ejecutes este script como root${NC}"
    echo -e "${YELLOW}El script pedirá sudo cuando sea necesario${NC}"
    exit 1
fi

# Función para obtener la ruta actual del binario en el Nix store
get_current_binary_path() {
    local binary_name="$1"
    if [ -L "/run/current-system/sw/bin/$binary_name" ]; then
        readlink -f "/run/current-system/sw/bin/$binary_name"
    else
        echo ""
    fi
}

# Función para limpiar entradas TCC viejas
clean_tcc_entries() {
    local binary_name="$1"
    local current_path="$2"

    echo -e "${YELLOW}🔍 Buscando entradas de $binary_name en TCC...${NC}"

    # Obtener todas las entradas del binario
    local entries=$(sudo sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" \
        "SELECT client, auth_value FROM access WHERE service='kTCCServiceAccessibility' AND client LIKE '%$binary_name%';" 2>/dev/null || echo "")

    if [ -z "$entries" ]; then
        echo -e "${YELLOW}⚠️  No se encontraron entradas de $binary_name en TCC${NC}"
        return 1
    fi

    echo -e "${BLUE}Entradas encontradas:${NC}"
    echo "$entries" | while IFS='|' read -r path auth_value; do
        if [ "$path" = "$current_path" ]; then
            echo -e "  ${GREEN}✓ $path (actual, auth=$auth_value)${NC}"
        else
            echo -e "  ${RED}✗ $path (vieja, auth=$auth_value)${NC}"
        fi
    done

    # Eliminar entradas viejas
    local removed=0
    echo "$entries" | while IFS='|' read -r path auth_value; do
        if [ "$path" != "$current_path" ]; then
            echo -e "${YELLOW}🗑️  Eliminando entrada vieja: $path${NC}"
            sudo tccutil --remove "$path" 2>/dev/null || true
            removed=$((removed + 1))
        fi
    done

    # Habilitar la entrada actual si está deshabilitada
    local current_auth=$(echo "$entries" | grep "$current_path" | cut -d'|' -f2)
    if [ "$current_auth" != "2" ]; then
        echo -e "${YELLOW}🔧 Habilitando $binary_name actual...${NC}"
        sudo tccutil --enable "$current_path" 2>/dev/null || true
    else
        echo -e "${GREEN}✓ $binary_name ya está habilitado${NC}"
    fi

    return 0
}

# Función para verificar si el binario está instalado
check_binary() {
    local binary_name="$1"
    if ! command -v "$binary_name" &> /dev/null; then
        echo -e "${RED}❌ $binary_name no está instalado${NC}"
        return 1
    fi
    echo -e "${GREEN}✓ $binary_name está instalado${NC}"
    return 0
}

# Verificar que tccutil está disponible
if ! command -v tccutil &> /dev/null; then
    echo -e "${RED}❌ tccutil no está instalado${NC}"
    echo -e "${YELLOW}Instálalo con: brew install tccutil${NC}"
    exit 1
fi

# Procesar yabai
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}Procesando yabai${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if check_binary "yabai"; then
    YABAI_PATH=$(get_current_binary_path "yabai")
    if [ -n "$YABAI_PATH" ]; then
        echo -e "${GREEN}Ruta actual: $YABAI_PATH${NC}"
        clean_tcc_entries "yabai" "$YABAI_PATH"
    else
        echo -e "${RED}❌ No se pudo determinar la ruta de yabai${NC}"
    fi
fi

# Procesar skhd
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}Procesando skhd${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if check_binary "skhd"; then
    SKHD_PATH=$(get_current_binary_path "skhd")
    if [ -n "$SKHD_PATH" ]; then
        echo -e "${GREEN}Ruta actual: $SKHD_PATH${NC}"
        clean_tcc_entries "skhd" "$SKHD_PATH"
    else
        echo -e "${RED}❌ No se pudo determinar la ruta de skhd${NC}"
    fi
fi

# Reiniciar daemon TCC
echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}Reiniciando servicios${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

echo -e "${YELLOW}🔄 Reiniciando daemon TCC...${NC}"
sudo killall tccd 2>/dev/null || true
sleep 2

# Reiniciar yabai
if command -v yabai &> /dev/null; then
    echo -e "${YELLOW}🔄 Reiniciando yabai...${NC}"
    launchctl kickstart -k "gui/$(id -u)/org.nixos.yabai" 2>/dev/null || true
    sleep 2

    # Verificar que yabai está funcionando
    if yabai -m query --displays &> /dev/null; then
        echo -e "${GREEN}✅ yabai está funcionando correctamente${NC}"
    else
        echo -e "${RED}❌ yabai no responde correctamente${NC}"
    fi
fi

# Reiniciar skhd
if command -v skhd &> /dev/null; then
    echo -e "${YELLOW}🔄 Reiniciando skhd...${NC}"
    launchctl kickstart -k "gui/$(id -u)/org.nixos.skhd" 2>/dev/null || true
    sleep 2

    # Verificar que skhd está corriendo
    if pgrep -x skhd &> /dev/null; then
        echo -e "${GREEN}✅ skhd está corriendo${NC}"
    else
        echo -e "${RED}❌ skhd no está corriendo${NC}"
    fi
fi

# Resumen final
echo -e "\n${BLUE}========================================${NC}"
echo -e "${GREEN}✨ Limpieza completada${NC}"
echo -e "${BLUE}========================================${NC}\n"

echo -e "${YELLOW}📝 Verifica que los atajos de teclado funcionen${NC}"
echo -e "${YELLOW}   Si no funcionan, es posible que necesites:${NC}"
echo -e "${YELLOW}   1. Cerrar sesión y volver a entrar${NC}"
echo -e "${YELLOW}   2. Reiniciar la computadora${NC}\n"
