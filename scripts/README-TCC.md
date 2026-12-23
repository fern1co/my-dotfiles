# TCC Permissions Fix para yabai y skhd

## Problema

Después de ejecutar `darwin-rebuild switch`, las rutas de los binarios de yabai y skhd en el Nix store cambian (el hash del store path cambia), pero las entradas viejas en la base de datos TCC (Transparency, Consent, and Control) de macOS quedan huérfanas.

Esto causa que yabai y skhd no puedan acceder a las funciones de accesibilidad, resultando en:
- yabai: `yabai: could not access accessibility features! abort..`
- skhd: Los atajos de teclado no funcionan

## Solución Automática

Ejecuta el script después de cada `darwin-rebuild`:

```bash
./scripts/fix-tcc-permissions.sh
```

### ¿Qué hace el script?

1. **Detecta** la ruta actual de yabai y skhd en el Nix store
2. **Lista** todas las entradas TCC existentes para estos binarios
3. **Elimina** las entradas viejas (con rutas del Nix store obsoletas)
4. **Habilita** las entradas actuales (si están deshabilitadas)
5. **Reinicia** el daemon TCC y los servicios de yabai/skhd
6. **Verifica** que todo esté funcionando

### Ejemplo de uso

```bash
# Después de hacer rebuild
darwin-rebuild switch --flake .

# Ejecutar el script de limpieza
./scripts/fix-tcc-permissions.sh
```

## Solución Manual

Si prefieres hacerlo manualmente o el script falla:

### 1. Ver entradas TCC actuales

```bash
sudo sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" \
  "SELECT client, auth_value FROM access WHERE service='kTCCServiceAccessibility' AND (client LIKE '%yabai%' OR client LIKE '%skhd%');"
```

### 2. Identificar la ruta actual

```bash
# yabai
readlink -f /run/current-system/sw/bin/yabai

# skhd
readlink -f /run/current-system/sw/bin/skhd
```

### 3. Eliminar entradas viejas

```bash
# Reemplaza /nix/store/HASH-viejo/... con la ruta vieja
sudo tccutil --remove /nix/store/77hlj19myn500wh53wsxdxqvacmrk6wl-yabai-7.1.16/bin/yabai
sudo tccutil --remove /nix/store/01xn47b1w5qnzpl51vswd0kjbyzp3zg7-skhd-0.3.9/bin/skhd
```

### 4. Habilitar entradas actuales

```bash
# Reemplaza /nix/store/HASH-actual/... con la ruta actual
sudo tccutil --enable /nix/store/n9550prljbs9k3bda6h4lpawb4i8jwi4-yabai-7.1.16/bin/yabai
sudo tccutil --enable /nix/store/iym81rakx8wxw5rw26zw93xqhhkvff8r-skhd-0.3.9/bin/skhd
```

### 5. Reiniciar servicios

```bash
# Reiniciar daemon TCC
sudo killall tccd && sleep 2

# Reiniciar yabai
launchctl kickstart -k gui/$(id -u)/org.nixos.yabai

# Reiniciar skhd
launchctl kickstart -k gui/$(id -u)/org.nixos.skhd
```

### 6. Verificar funcionamiento

```bash
# yabai
yabai -m query --displays

# skhd (verificar que el proceso está corriendo)
pgrep -fl skhd
```

## Valores de auth_value en TCC

- `0` = Denied (Denegado) ❌
- `1` = Unknown (Desconocido) ⚠️
- `2` = Allowed (Permitido) ✅
- `3` = Limited (Limitado) ⚠️

## Prerrequisitos

- **tccutil**: Instalar con `brew install tccutil`
- **SIP**: Debe estar deshabilitado para ciertas operaciones de yabai (scripting addition)

## Troubleshooting

### El script no encuentra tccutil

```bash
brew install tccutil
```

### Los permisos siguen sin funcionar después del script

1. Cierra sesión y vuelve a entrar
2. Si aún no funciona, reinicia la computadora

### Error: "Operation not permitted"

Asegúrate de que Terminal o tu emulador de terminal tenga permisos de "Full Disk Access" en:
System Settings → Privacy & Security → Full Disk Access

## Referencias

- [yabai TCC issues on macOS Sequoia](https://github.com/koekeishiya/yabai/issues/2688)
- [tccutil GitHub](https://github.com/jacobsalmela/tccutil)
- [nix-darwin yabai module](https://nix-darwin.github.io/nix-darwin/manual/)

## Automatización Futura

Idealmente, este proceso debería automatizarse como parte del `darwin-rebuild`, pero requiere:
1. Permisos sudo (no disponible durante el build)
2. Acceso a la base de datos TCC (protegida por SIP)

Por ahora, el script manual es la mejor solución disponible.
