# Dotfiles (Arch Linux / Omarchy + Hyprland)

Portable, GNU Stow–managed dotfiles designed to sync cleanly between desktop and laptop without overwriting machine-specific hardware configs.

## Packages

| Package | Contents |
|---|---|
| `shell` | `.bashrc`, `.bash_profile`, `.profile`, `.XCompose` |
| `hypr` | `hyprland.lua`, `bindings.lua`, `looknfeel.lua`, `autostart.lua`, `games.lua`, `hyprsunset.conf` |
| `omarchy` | `shell.json`, `shell.toml`, `dock-settings.json`, `omadock.json`, `nightshade.conf`, `branding/`, `extensions/`, `themes/`, `themed/`, active `hooks/` |
| `terminals` | `foot`, `kitty`, `ghostty`, `alacritty` |
| `nvim` | LazyVim configuration (`~/.config/nvim`) |
| `cli` | `starship.toml`, `btop`, `git`, `lazygit`, `lazydocker`, `tmux`, `mise`, `sioyek`, `cliamp` |
| `omafeed` | `~/.config/omafeed/settings.toml` (RSS reader UI settings; SQLite DB stays local) |
| `env` | `uwsm/`, `environment.d/`, browser Wayland flags, `xdg-terminals.list` |
| `systemd` | User units (`proton-port-sync.service`) |
| `bin` | Portable `~/.local/bin` helper scripts (including `zotero-toggle`) |
| `zotero` | Non-stow setup script (`zotero/setup.sh`): renders portable `user.js` + installs `.xpi` plugins into the detected Zotero profile |

## Intentionally Excluded (Machine-Specific)

These stay local to each machine and are never overwritten because `install.sh` runs `stow --no-folding`:

- `~/.config/hypr/monitors.lua`
- `~/.config/hypr/hyprmoncfg-monitors.lua`
- `~/.config/hypr/input.lua`
- `~/.config/hypr/omacontrol.lua`
- Desktop-only PipeWire/WirePlumber bridges, GPU/tablet tools (`lact`, `OpenTabletDriver`, DaVinci Resolve wrappers)

## Setup on a New Machine (Laptop / Fresh Install)

```bash
sudo pacman -S --needed stow git
git clone git@github.com:Irfrit/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles

# Preview first (no changes)
./install.sh --dry-run

# Stow all packages + symlink Discord client theme dirs
./install.sh

# Or stow only specific packages:
./install.sh shell hypr nvim
```

Existing conflicting files are automatically backed up to `~/.dotfiles-backup-<timestamp>/`.

## Discord Themes

`install.sh` symlinks `~/.config/equibop/themes`, `~/.config/Vencord/themes`, `~/.config/Equicord/themes`, and `~/.config/rustcord/themes` to `~/.config/vesktop/themes`, so Omarchy's `10-discord.sh` theme-set hook keeps all installed Discord clients in sync automatically.

## Zotero

Zotero's Hyprland scratchpad binding (`SUPER + SHIFT + Z` → `zotero-toggle`) and autostart live in `hypr` + `bin`. Its profile directory (`~/.zotero/zotero/<random>.default/`) has a random name per install, so `zotero/setup.sh` (also invoked by `./install.sh` or `./install.sh zotero`) detects the active profile from `profiles.ini`, writes a portable `user.js` (with `$HOME` substituted for `~/Zotero` and `~/ZoteroFiles`), and installs any missing plugins from `zotero/plugins.tsv` (downloading official GitHub releases and copying the two small local `.xpi`s from `zotero/local-plugins/`). On a fresh machine, launch `zotero` once to initialize its profile, then run `./install.sh zotero`.
