# Home-manager configuration for macbook-n1co-2
{
  lib,
  inputs,
  username,
}: {
  config,
  pkgs,
  ...
}: let
  # Out-of-store symlink into this repo, so edits apply without a rebuild.
  dotfile = path:
    config.lib.file.mkOutOfStoreSymlink "/Users/${username}/Documents/DevOps/my-dotfiles/${path}";
in {
  imports = [
    ../../../modules/home-manager/tmux-sessionizer.nix
  ];

  # Host-specific packages
  home.packages = with pkgs; [
    sqlcmd
    kubectx # includes kubectx and kubens
    (callPackage ../../packages/claude-powerline.nix {})
  ];

  # Add ~/.local/bin to PATH (claude, and other user-installed tools)
  home.sessionPath = ["$HOME/.local/bin"];

  # SketchyBar: symlink ~/.config/sketchybar straight to the repo (out of store),
  # so edits apply with `sketchybar --reload` without a rebuild.
  xdg.configFile."sketchybar".source = dotfile "sketchybar";

  # Herdr (TUI) and Herdr app: linked item by item, never the whole directory,
  # because both write state (sessions, sockets, PR data) next to their config.
  # See herdr-app/README.md.
  xdg.configFile."herdr/config.toml".source = dotfile "herdr/config.toml";
  xdg.configFile."herdr-app/keys.json".source = dotfile "herdr-app/keys.json";
  xdg.configFile."herdr-app/settings.json".source = dotfile "herdr-app/settings.json";
  xdg.configFile."herdr-app/layouts/mission.json".source = dotfile "herdr-app/layouts/mission.json";
  xdg.configFile."herdr-app/themes/tokyo-night.json".source = dotfile "herdr-app/themes/tokyo-night.json";
  xdg.configFile."herdr-app/mods/mission".source = dotfile "herdr-app/mods/mission";
  xdg.configFile."herdr-app/mods/prefix".source = dotfile "herdr-app/mods/prefix";
  xdg.configFile."herdr-app/mods/pr-flow".source = dotfile "herdr-app/mods/pr-flow";
  home.file.".local/bin/cc-herdr".source = dotfile "herdr/bin/cc-herdr";
  home.file.".local/bin/herdr-migrate-agents.sh".source = dotfile "herdr/bin/herdr-migrate-agents.sh";

  # Claude Code statusline. ~/.claude/claude-powerline.json, if present, wins over this.
  xdg.configFile."claude-powerline/config.json".text = builtins.toJSON {
    theme = "tokyo-night"; # same palette as sketchybar
    display.style = "powerline";
  };

  # Claude Code writes to settings.json itself, so it can't be a read-only link:
  # add the statusline only when none is set, and keep everything else.
  home.activation.claudePowerline = lib.hm.dag.entryAfter ["writeBoundary"] ''
    settings="$HOME/.claude/settings.json"
    if [ ! -s "$settings" ]; then
      run mkdir -p "$HOME/.claude"
      [ -n "''${DRY_RUN:-}" ] || echo '{}' > "$settings"
    fi
    if updated=$(${pkgs.jq}/bin/jq \
      --arg cmd "/etc/profiles/per-user/${username}/bin/claude-powerline" \
      '.statusLine //= {type: "command", command: $cmd}' "$settings"); then
      [ -n "''${DRY_RUN:-}" ] || printf '%s\n' "$updated" > "$settings"
    else
      warnEcho "Could not read $settings; claude-powerline was not enabled"
    fi
  '';

  # Kubernetes aliases
  home.shellAliases = {
    k = "kubectl";
    kx = "kubectx";
    kn = "kubens";
    kpf = "kubectl port-forward";
    k9c = "k9s --context $(kubectl config get-contexts -o name | fzf)";
  };

  # Script para lanzar k9s con selector de contexto
  home.file.".local/bin/k9s-launcher.sh" = {
    executable = true;
    text = ''
      #!/bin/zsh
      source ~/.zshrc
      ctx=$(kubectl config get-contexts -o name | fzf)
      if [ -n "$ctx" ]; then
        yabai -m window --toggle float  # Quitar floating, pasar a tiled
        k9s --context "$ctx"
      fi
    '';
  };

  # Script para lanzar kitty con tmux-sessionizer
  home.file.".local/bin/kitty-tmux-launcher.sh" = {
    executable = true;
    text = ''
      #!/bin/zsh
      source ~/.zshrc

      # Intentar tmux-sessionizer, capturar selección
      selected=$(tmux-sessionizer 2>/dev/null)

      # Si no hay selección (escape), preguntar por nueva sesión
      if [ -z "$selected" ]; then
        echo -n "Nombre de nueva sesión tmux (Enter para cancelar): "
        read session_name
        if [ -n "$session_name" ]; then
          tmux new-session -s "$session_name" -c ~
        else
          # Si cancela, abrir shell normal
          exec zsh
        fi
      fi
    '';
  };

  # Script para abrir ArgoCD con selector de instancia
  home.file.".local/bin/argocd-launcher.sh" = {
    executable = true;
    text = ''
      #!/bin/zsh
      source ~/.zshrc

      # Lista de instancias ArgoCD
      instances=(
        "argocd.cross.n1co.com"
        "argocd-dev.cross-core.n1co.com"
        "argocd-prd.cross-core.n1co.com"
      )

      # Seleccionar instancia con fzf
      selected=$(printf '%s\n' "''${instances[@]}" | fzf --prompt="ArgoCD Instance: ")

      # Si se seleccionó algo, abrir en Chrome
      if [ -n "$selected" ]; then
        open -na "Google Chrome" --args --new-window "https://$selected"
      fi
    '';
  };

  # tmux session manager
  programs.tmuxSessionizer = {
    enable = true;
    projectDirs = ["~/Documents/DevOps" "~/Documents/Development"];
    enableFzf = true;
    enableRofi = false;
    enableSpotlight = true;
    defaultTerminal = "${pkgs.kitty}/bin/kitty";
  };

  # skhd config for yabai
  home.file.".config/skhd/skhdrc".text = ''
    # ============================================
    # FOCUS - Cambiar foco entre ventanas
    # ============================================

    # Vim-style navigation
    alt - h : yabai -m window --focus west
    alt - j : yabai -m window --focus south
    alt - k : yabai -m window --focus north
    alt - l : yabai -m window --focus east

    # ============================================
    # SWAP - Intercambiar ventanas
    # ============================================

    shift + alt - h : yabai -m window --swap west
    shift + alt - j : yabai -m window --swap south
    shift + alt - k : yabai -m window --swap north
    shift + alt - l : yabai -m window --swap east

    # ============================================
    # MOVE - Mover ventanas
    # ============================================

    shift + cmd - h : yabai -m window --warp west
    shift + cmd - j : yabai -m window --warp south
    shift + cmd - k : yabai -m window --warp north
    shift + cmd - l : yabai -m window --warp east

    # ============================================
    # RESIZE - Redimensionar ventanas
    # ============================================

    # Expandir
    ctrl + alt - h : yabai -m window --resize left:-50:0
    ctrl + alt - j : yabai -m window --resize bottom:0:50
    ctrl + alt - k : yabai -m window --resize top:0:-50
    ctrl + alt - l : yabai -m window --resize right:50:0

    # Contraer
    ctrl + shift + alt - h : yabai -m window --resize left:50:0
    ctrl + shift + alt - j : yabai -m window --resize bottom:0:-50
    ctrl + shift + alt - k : yabai -m window --resize top:0:50
    ctrl + shift + alt - l : yabai -m window --resize right:-50:0

    # Balance (igualar tamanos)
    shift + alt - 0 : yabai -m space --balance

    # ============================================
    # ROTATION & FLIP
    # ============================================

    alt - r : yabai -m space --rotate 90
    shift + alt - r : yabai -m space --rotate 270
    alt - x : yabai -m space --mirror x-axis
    alt - y : yabai -m space --mirror y-axis

    # ============================================
    # LAYOUTS
    # ============================================

    # Toggle layout (BSP/Float)
    alt - space : yabai -m space --layout $(yabai -m query --spaces --space | jq -r 'if .type == "bsp" then "float" else "bsp" end')

    # Toggle window float
    shift + alt - space : yabai -m window --toggle float --grid 4:4:1:1:2:2

    # Toggle fullscreen
    alt - f : yabai -m window --toggle zoom-fullscreen

    # Toggle split orientation
    alt - e : yabai -m window --toggle split

    # ============================================
    # SPACES - Cambiar entre escritorios
    # ============================================

    alt - 1 : yabai -m space --focus 1
    alt - 2 : yabai -m space --focus 2
    alt - 3 : yabai -m space --focus 3
    alt - 4 : yabai -m space --focus 4
    alt - 5 : yabai -m space --focus 5
    alt - 6 : yabai -m space --focus 6

    # Mover ventana a espacio
    shift + alt - 1 : yabai -m window --space 1
    shift + alt - 2 : yabai -m window --space 2
    shift + alt - 3 : yabai -m window --space 3
    shift + alt - 4 : yabai -m window --space 4
    shift + alt - 5 : yabai -m window --space 5
    shift + alt - 6 : yabai -m window --space 6

    # Navegar espacios
    alt - n : yabai -m space --focus next
    alt - p : yabai -m space --focus prev
    alt - tab : yabai -m space --focus recent

    # ============================================
    # DISPLAYS - Multi-monitor
    # ============================================

    # Focus display
    ctrl + alt - 1 : yabai -m display --focus 1
    ctrl + alt - 2 : yabai -m display --focus 2
    ctrl + alt - 3 : yabai -m display --focus 3

    # Mover ventana a display
    ctrl + shift + alt - 1 : yabai -m window --display 1; yabai -m display --focus 1
    ctrl + shift + alt - 2 : yabai -m window --display 2; yabai -m display --focus 2
    ctrl + shift + alt - 3 : yabai -m window --display 3; yabai -m display --focus 3

    # ============================================
    # WINDOW MANAGEMENT
    # ============================================

    # Cerrar ventana
    shift + alt - w : yabai -m window --close

    # Minimizar
    shift + alt - m : yabai -m window --minimize

    # Stack windows
    shift + alt - s : yabai -m window --stack next
    shift + alt - d : yabai -m window --stack prev

    # ============================================
    # RESTART & RELOAD
    # ============================================

    # Restart yabai
    ctrl + alt + cmd - r : launchctl kickstart -k "gui/$UID/org.nixos.yabai"

    # Reload skhd
    ctrl + alt + cmd - s : skhd --reload

    # sketchybar
    ctrl + alt + cmd - b : sketchybar --reload

    # ============================================
    # APP LAUNCHERS - Abrir aplicaciones
    # ============================================

    # Nueva ventana de Kitty con tmux-sessionizer
    shift + alt - q : /bin/bash -c 'kitty --single-instance -e ~/.local/bin/kitty-tmux-launcher.sh'

    # Abrir nueva ventana de Chrome
    alt - w : open -na "Google Chrome" --args --new-window

    # Abrir GitHub Desktop
    alt - g : open -a "GitHub Desktop"

    # Abrir k9s con selector de contexto en space 3
    cmd + alt - k : yabai -m space --focus 3 && /bin/zsh -lc 'kitty --single-instance --title k9s -e ~/.local/bin/k9s-launcher.sh'

    # Abrir ArgoCD con selector de instancia en Chrome
    cmd + alt - a : /bin/zsh -lc 'kitty --single-instance --title argocd -e ~/.local/bin/argocd-launcher.sh'
  '';
}
