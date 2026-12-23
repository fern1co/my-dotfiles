# SketchyBar · V3 Cockpit / HUD

Setup completo de SketchyBar al estilo HUD de aviación. Tokyo Night midnight + neon cyan accents. Optimizado para flujo DevOps + Claude Code + aerospace.

## Visual
- **Bar 44px**, fondo `#0e0f17` con borde neon glow inferior
- **Workspaces** con underline glow al activo (TERM/WEB/KBS/MSG/$/⊕)
- **Brackets `[ ]`** envuelven cada cluster de datos
- **Reloj central** con corchetes neon, HH:MM 20pt + fecha 9pt
- **Sparklines + bars** vivos para CPU/RAM/Claude
- **Status dots** con glow para k8s health
- Tipografía: **JetBrains Mono** (datos) + **sketchybar-app-font** (glyphs SF)

## Estructura

```
~/.config/sketchybar/
├── sketchybarrc                # entry point
├── colors.sh                   # paleta Tokyo Night
├── icons.sh                    # codepoints SF Symbols
├── items/
│   ├── workspaces.sh           # aerospace workspaces
│   ├── front_app.sh            # app activa + path
│   ├── clock.sh                # reloj central HUD
│   ├── git.sh                  # branch + dirty
│   ├── k8s.sh                  # ctx/ns + health
│   ├── claude.sh               # tokens del día + sparkline
│   ├── cpu.sh                  # cpu % + bars
│   ├── ram.sh                  # ram + sparkline
│   ├── disk.sh                 # disco libre
│   ├── wifi.sh                 # ssid
│   ├── brightness.sh           # brillo
│   └── battery.sh              # batería interna
└── plugins/
    ├── aerospace.sh            # update workspace highlight
    ├── clock.sh                # tick segundero
    ├── git.sh                  # plugin de actualización
    ├── k8s.sh
    ├── claude.sh
    ├── cpu.sh
    ├── ram.sh
    ├── disk.sh
    ├── wifi.sh
    ├── brightness.sh
    ├── battery.sh
    └── front_app.sh
```

## Instalación rápida

```bash
# 1. Dependencias
brew tap FelixKratz/formulae
brew install sketchybar jq
brew install --cask font-jetbrains-mono sf-symbols
brew tap homebrew/cask-fonts
brew install --cask sketchybar-app-font

# 2. Copiar config (desde el directorio de este paquete)
cp -r cockpit-config/* ~/.config/sketchybar/
chmod +x ~/.config/sketchybar/sketchybarrc
chmod +x ~/.config/sketchybar/items/*.sh
chmod +x ~/.config/sketchybar/plugins/*.sh

# 3. Hook con aerospace — añadir al final de ~/.aerospace.toml:
exec-on-workspace-change = ['/bin/bash', '-c',
  'sketchybar --trigger aerospace_workspace_change FOCUSED_WORKSPACE=$AEROSPACE_FOCUSED_WORKSPACE'
]

# 4. Hook con kitty — pasar CWD al cache para git.sh
# añadir a ~/.config/kitty/kitty.conf:
allow_remote_control yes
listen_on unix:/tmp/kitty
# y un alias en tu shell para refrescar git:
alias cdg='echo "$PWD" > ~/.cache/git-current && sketchybar --trigger git_update'

# 5. Arrancar
brew services start sketchybar
# o si ya estaba corriendo:
sketchybar --reload
```

## Notas para Claude Code

Este setup está pensado para iterarse. Pídele a Claude Code:

- **"Añade un item de VPN status"** — patrón: nuevo `items/vpn.sh` que llama a `plugins/vpn.sh`, luego un `--add item vpn right` al sketchybarrc.
- **"Cambia el accent neon a magenta"** — solo edita `NEON=` en `colors.sh`.
- **"Quiero el reloj a la derecha y no al centro"** — cambia la posición en `items/clock.sh` de `center` a `right` y ajusta el padding.
- **"Quita los brackets en cpu/ram"** — borra los items `bracket.cpu_box` etc del sketchybarrc.

Todos los plugins son idempotentes: imprime `--set <name> ...` y SketchyBar hace diffing.
