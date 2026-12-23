#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZOTERO_ROOT="$HOME/.zotero/zotero"
PROFILES_INI="$ZOTERO_ROOT/profiles.ini"
DRY_RUN=0
SKIP_PLUGINS=0

usage() {
  cat <<'EOF'
Usage: ./zotero/setup.sh [--dry-run] [--no-plugins]

Installs portable Zotero preferences (user.js) and missing .xpi plugins into
the active Zotero profile detected from ~/.zotero/zotero/profiles.ini.
EOF
}

for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    -n|--dry-run) DRY_RUN=1 ;;
    --no-plugins) SKIP_PLUGINS=1 ;;
    *) echo "Unknown argument: $arg" >&2; usage >&2; exit 1 ;;
  esac
done

detect_profile_dir() {
  if [[ -f "$PROFILES_INI" ]]; then
    local rel="" path="" default="" first_path="" first_rel=""
    local line
    while IFS= read -r line || [[ -n "$line" ]]; do
      line="${line%$'\r'}"
      if [[ "$line" =~ ^\[Profile ]]; then
        if [[ -n "$path" && "$default" == "1" ]]; then
          break
        fi
        rel="1"
        path=""
        default="0"
      elif [[ "$line" =~ ^IsRelative=(.*)$ ]]; then
        rel="${BASH_REMATCH[1]}"
      elif [[ "$line" =~ ^Path=(.*)$ ]]; then
        path="${BASH_REMATCH[1]}"
        if [[ -z "$first_path" ]]; then
          first_path="$path"
          first_rel="$rel"
        fi
      elif [[ "$line" =~ ^Default=(.*)$ ]]; then
        default="${BASH_REMATCH[1]}"
      fi
    done < "$PROFILES_INI"

    if [[ -z "$path" || "$default" != "1" ]]; then
      path="$first_path"
      rel="${first_rel:-1}"
    fi

    if [[ -n "$path" ]]; then
      if [[ "$rel" == "1" ]]; then
        printf '%s/%s\n' "$ZOTERO_ROOT" "$path"
      else
        printf '%s\n' "$path"
      fi
      return 0
    fi
  fi

  # Fallback: first *.default* directory
  local candidate
  for candidate in "$ZOTERO_ROOT"/*.default*; do
    if [[ -d "$candidate" ]]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done

  return 1
}

if ! PROFILE_DIR="$(detect_profile_dir)" || [[ ! -d "$PROFILE_DIR" ]]; then
  echo "Zotero profile not found in $ZOTERO_ROOT — skipping."
  echo "  Install Zotero, launch it once to create a profile, then run:"
  echo "  ./zotero/setup.sh"
  exit 0
fi

echo "Zotero profile: $PROFILE_DIR"

# 1. Render user.js from template with $HOME substituted
USER_JS="$PROFILE_DIR/user.js"
ESCAPED_HOME="$(printf '%s\n' "$HOME" | sed 's/[&/\]/\\&/g')"

if [[ $DRY_RUN -eq 1 ]]; then
  echo "[dry-run] would write $USER_JS (with __HOME__ -> $HOME)"
  echo "[dry-run] would ensure $HOME/Zotero and $HOME/ZoteroFiles exist"
else
  mkdir -p "$HOME/Zotero" "$HOME/ZoteroFiles"
  tmp_js="$(mktemp)"
  trap 'rm -f "$tmp_js"' EXIT
  sed "s/__HOME__/$ESCAPED_HOME/g" "$SCRIPT_DIR/user.js.tpl" > "$tmp_js"
  if [[ -f "$USER_JS" ]] && cmp -s "$tmp_js" "$USER_JS"; then
    echo "Zotero user.js already up to date"
  else
    mv "$tmp_js" "$USER_JS"
    echo "Wrote $USER_JS"
  fi
fi

# 2. Install missing plugins into <profile>/extensions/
if [[ $SKIP_PLUGINS -eq 1 ]]; then
  exit 0
fi

EXT_DIR="$PROFILE_DIR/extensions"
[[ $DRY_RUN -eq 1 ]] || mkdir -p "$EXT_DIR"

installed_any=0
while IFS=$'\t' read -r addon_id source || [[ -n "$addon_id" ]]; do
  [[ -z "$addon_id" || "$addon_id" == \#* ]] && continue
  target="$EXT_DIR/$addon_id.xpi"
  if [[ -f "$target" ]]; then
    continue
  fi

  if [[ "$source" == "local" ]]; then
    local_xpi="$SCRIPT_DIR/local-plugins/$addon_id.xpi"
    if [[ ! -f "$local_xpi" ]]; then
      echo "Warning: missing vendored plugin $local_xpi" >&2
      continue
    fi
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "[dry-run] would copy $local_xpi -> $target"
    else
      cp "$local_xpi" "$target"
      echo "Installed Zotero plugin (local): $addon_id"
      installed_any=1
    fi
  else
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "[dry-run] would download $source -> $target"
    else
      if ! command -v curl >/dev/null 2>&1; then
        echo "Error: curl is required to download Zotero plugins." >&2
        exit 1
      fi
      tmp_xpi="$(mktemp "$EXT_DIR/.${addon_id}.XXXXXX.xpi")"
      if curl -fsSL --retry 2 "$source" -o "$tmp_xpi"; then
        mv "$tmp_xpi" "$target"
        echo "Installed Zotero plugin: $addon_id"
        installed_any=1
      else
        rm -f "$tmp_xpi"
        echo "Warning: failed to download $addon_id from $source" >&2
      fi
    fi
  fi
done < "$SCRIPT_DIR/plugins.tsv"

if [[ $DRY_RUN -eq 0 && $installed_any -eq 1 ]] && pgrep -x zotero-bin >/dev/null 2>&1; then
  echo "Note: Zotero is currently running; restart it to load newly installed plugins/prefs."
fi
