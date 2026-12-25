#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_PACKAGES=(shell hypr omarchy terminals nvim cli omafeed env systemd bin)
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
RUN_ZOTERO=0
EXPLICIT_PACKAGES=0
PACKAGES=()

usage() {
  cat <<'EOF'
Usage: ./install.sh [--dry-run] [package...]

Stows portable dotfiles into $HOME using `stow --no-folding` so directories
like ~/.config/hypr and ~/.config/omarchy stay real directories and
machine-specific files (monitors.lua, input.lua, hyprmoncfg-monitors.lua)
are never overwritten or tracked.

Available packages:
  shell hypr omarchy terminals nvim cli omafeed env systemd bin zotero
EOF
}

for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    -n|--dry-run) DRY_RUN=1 ;;
    zotero) RUN_ZOTERO=1; EXPLICIT_PACKAGES=1 ;;
    *) PACKAGES+=("$arg"); EXPLICIT_PACKAGES=1 ;;
  esac
done

if [[ $EXPLICIT_PACKAGES -eq 0 ]]; then
  PACKAGES=("${DEFAULT_PACKAGES[@]}")
  RUN_ZOTERO=1
fi

if ! command -v stow >/dev/null 2>&1; then
  echo "GNU Stow is not installed. Install it first:"
  echo "  sudo pacman -S --needed stow"
  exit 1
fi

# Ensure key XDG directories exist as real directories so Stow never folds them
ensure_real_dirs() {
  local dirs=(
    "$HOME/.config"
    "$HOME/.config/hypr"
    "$HOME/.config/omarchy"
    "$HOME/.config/omarchy/hooks/theme-set.d"
    "$HOME/.config/omarchy/hooks/post-update.d"
    "$HOME/.config/omarchy/themes"
    "$HOME/.config/omarchy/themed"
    "$HOME/.config/omarchy/extensions"
    "$HOME/.config/omarchy/branding"
    "$HOME/.config/omafeed"
    "$HOME/.config/uwsm/env.d"
    "$HOME/.config/environment.d"
    "$HOME/.config/systemd/user"
    "$HOME/.local/bin"
  )
  for d in "${dirs[@]}"; do
    [[ $DRY_RUN -eq 1 ]] || mkdir -p "$d"
  done
}

# Move any existing target files (or non-stow symlinks) that would collide with Stow into BACKUP_DIR
backup_conflicts() {
  local pkg="$1"
  local backed_up=0
  while IFS= read -r -d '' src; do
    local rel="${src#"$DOTFILES_DIR/$pkg/"}"
    local dst="$HOME/$rel"
    local should_backup=0
    if [[ -L "$dst" ]]; then
      local resolved
      resolved="$(readlink -f "$dst" 2>/dev/null || true)"
      if [[ "$resolved" != "$DOTFILES_DIR/"* ]]; then
        should_backup=1
      fi
    elif [[ -e "$dst" ]]; then
      should_backup=1
    fi

    if [[ $should_backup -eq 1 ]]; then
      if [[ $DRY_RUN -eq 1 ]]; then
        echo "[dry-run] would back up $dst -> $BACKUP_DIR/$rel"
      else
        mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
        mv "$dst" "$BACKUP_DIR/$rel"
        backed_up=1
      fi
    fi
  done < <(find "$DOTFILES_DIR/$pkg" -mindepth 1 \( -type f -o -type l \) -print0)

  if [[ $backed_up -eq 1 ]]; then
    echo "Backed up existing files for '$pkg' to $BACKUP_DIR"
  fi
}

# Symlink Discord client theme folders so Vesktop, Equibop & RustCord share Omarchy themes
setup_discord_themes() {
  local primary="$HOME/.config/vesktop/themes"
  local clients=(
    "$HOME/.config/equibop/themes"
    "$HOME/.config/Vencord/themes"
    "$HOME/.config/Equicord/themes"
    "$HOME/.config/rustcord/themes"
  )

  if [[ $DRY_RUN -eq 1 ]]; then
    echo "[dry-run] would symlink Discord client theme dirs to $primary"
    return
  fi

  mkdir -p "$primary"
  for target in "${clients[@]}"; do
    local parent
    parent="$(dirname "$target")"
    if [[ -d "$parent" ]]; then
      if [[ -L "$target" ]]; then
        ln -sfn "$primary" "$target"
      elif [[ -d "$target" ]]; then
        cp -rn "$target"/. "$primary"/ 2>/dev/null || true
        rm -rf "$target"
        ln -s "$primary" "$target"
      else
        ln -s "$primary" "$target"
      fi
    fi
  done
}

ensure_real_dirs

for pkg in "${PACKAGES[@]}"; do
  if [[ ! -d "$DOTFILES_DIR/$pkg" ]]; then
    echo "Unknown package: $pkg" >&2
    exit 1
  fi
  backup_conflicts "$pkg"
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "[dry-run] stow --no-folding -R -t $HOME $pkg"
    stow -n -v --no-folding -R -d "$DOTFILES_DIR" -t "$HOME" "$pkg" || true
  else
    stow --no-folding -R -d "$DOTFILES_DIR" -t "$HOME" "$pkg"
    echo "Stowed: $pkg"
  fi
done

if [[ ${#PACKAGES[@]} -gt 0 ]]; then
  setup_discord_themes
fi

if [[ $RUN_ZOTERO -eq 1 && -x "$DOTFILES_DIR/zotero/setup.sh" ]]; then
  if [[ $DRY_RUN -eq 1 ]]; then
    "$DOTFILES_DIR/zotero/setup.sh" --dry-run
  else
    "$DOTFILES_DIR/zotero/setup.sh"
  fi
fi

cat <<'EOF'

Done! Machine-specific files were intentionally NOT touched:
  - ~/.config/hypr/monitors.lua
  - ~/.config/hypr/hyprmoncfg-monitors.lua
  - ~/.config/hypr/input.lua

On a fresh laptop, make sure monitors.lua and input.lua exist (Omarchy creates
them by default; otherwise run `omarchy refresh hyprland` before `./install.sh`).
EOF
