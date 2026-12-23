# Herdr y Herdr app

Config propia de [Herdr](https://herdr.dev). `lib/darwin/macbook-n1co/home.nix` enlaza
cada ítem a su lugar con symlinks que apuntan a este repo: los cambios no necesitan rebuild.

| Repo | Destino | Qué es |
|---|---|---|
| `herdr/config.toml` | `~/.config/herdr/` | TUI: tema tokyo-night, teclas estilo tmux (prefijo `ctrl+a`) |
| `herdr/bin/*` | `~/.local/bin/` | `cc-herdr` (agente en su worktree/workspace) y `herdr-migrate-agents.sh` |
| `herdr-app/keys.json`, `settings.json` | `~/.config/herdr-app/` | Atajos y preferencias de la app |
| `herdr-app/layouts/mission.json` | `~/.config/herdr-app/layouts/` | Layout Mission Control |
| `herdr-app/themes/*.json` | `~/.config/herdr-app/themes/` | Tema tokyo-night (los demás vienen con la app) |
| `herdr-app/mods/mission` | `~/.config/herdr-app/mods/` | Paneles y telemetría de Mission Control |
| `herdr-app/mods/prefix` | `~/.config/herdr-app/mods/` | Prefijo `ctrl-a` estilo tmux |
| `herdr-app/mods/pr-flow` | `~/.config/herdr-app/mods/` | De terceros: [jjangsky/herdr-pr-flow](https://github.com/jjangsky/herdr-pr-flow) v0.6.0 (MIT) |

## Qué no se versiona

Este repo es público. `shared.json`, `data/`, `view.json`, `session*.json`, `telemetry/` y los
logs son estado, e incluyen rutas, repos y PRs privados. Los demás layouts y mods, `frame/`,
`icons/`, `AGENTS.md` y los `*.d.ts` los reescribe la app. No enlaces los directorios enteros.

## Máquina nueva

1. `make switch` (instala `herdr` y `herdr-app` con Homebrew)
2. Abrí Herdr app una vez, para que cree sus layouts y mods.
3. Elegí el layout: `herdr-app do layout.switch --name mission`
4. Los hooks de estado de los agentes se generan con `herdr integration`.

Mission Control usa la fuente JetBrains Mono, `python3`, `gh` y `hc`; Leapp y Pritunl son opcionales.
Si elegís un tema en el picker, pisa los colores translúcidos del layout; se recupera con
`herdr-app do app.theme --name moss`.
