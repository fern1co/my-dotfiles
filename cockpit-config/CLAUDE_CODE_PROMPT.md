# Prompt para Claude Code

Pega esto en Claude Code para que aplique el setup:

---

Soy usuario de macOS con sketchybar + aerospace + kitty + nvim. Tengo el config actual en `~/.config/sketchybar/`.

Voy a darte un paquete de configuración nueva ("V3 Cockpit / HUD" estilo Tokyo Night). Necesito que:

1. **Hagas backup** de mi config actual a `~/.config/sketchybar.backup-$(date +%Y%m%d-%H%M%S)/`
2. **Reemplaces** la config con los archivos en `cockpit-config/` de este proyecto:
   - `sketchybarrc` → `~/.config/sketchybar/sketchybarrc`
   - `colors.sh` → `~/.config/sketchybar/colors.sh`
   - `icons.sh` → `~/.config/sketchybar/icons.sh`
   - Todo `items/*.sh` → `~/.config/sketchybar/items/`
   - Todo `plugins/*.sh` → `~/.config/sketchybar/plugins/`
3. **Apliques permisos**: `chmod +x` a todos los `.sh` y al `sketchybarrc`
4. **Verifiques dependencias** (instala lo que falte):
   - `brew install jq brightness`
   - `brew install --cask sf-symbols`
   - `brew tap homebrew/cask-fonts && brew install --cask sketchybar-app-font`
5. **Configures el hook de aerospace**: añade al final de `~/.aerospace.toml`:
   ```toml
   exec-on-workspace-change = ['/bin/bash', '-c',
     'sketchybar --trigger aerospace_workspace_change FOCUSED_WORKSPACE=$AEROSPACE_FOCUSED_WORKSPACE'
   ]
   ```
   (si la línea ya existe, déjala)
6. **Añade alias `cdg` a mi shell** (`~/.zshrc` o `~/.bashrc`):
   ```bash
   cdg() { cd "$@" && echo "$PWD" > ~/.cache/git-current && sketchybar --trigger git_update 2>/dev/null; }
   ```
7. **Arranca sketchybar**: `sketchybar --reload` (o `brew services restart sketchybar` si está desactivado)
8. **Verifica** corriendo `sketchybar --query bar` y muéstrame la salida — debe responder con altura 44 y color `0xff0e0f17`.

Después de aplicar, dime:
- Si algún plugin falla (mira `~/Library/Logs/sketchybar.log` o ejecuta cualquier `plugins/*.sh` directamente)
- Si los glyphs no aparecen (suele ser fuente faltante — confirma que `sketchybar-app-font` esté en `~/Library/Fonts/`)
- Si el archivo `~/.claude/usage.json` no existe — créame un stub con `{"daily":{"percent_used":0,"tokens_used":0}}` para que `claude.sh` no falle

**Importante**: si encuentras conflictos con mi config previa (items con el mismo nombre, plugins con paths diferentes), preserva mi versión y solo añade lo nuevo, preguntándome antes de sobrescribir.
