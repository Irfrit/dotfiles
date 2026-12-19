#!/usr/bin/env bash
# Omarchy theme-set hook: keep Sioyek in sync with the active Omarchy theme.
#
# Sioyek 2.x has no theme files - it reads colours from prefs_user.config as
# space-separated RGB(A) floats in the 0-1 range. This hook translates the
# active theme's colors.toml into that format and rewrites only a marked block,
# leaving every other user preference untouched.
#
# Install with: omarchy hook install theme-set <path-to-this-file>

set -uo pipefail

THEME_SLUG="${1:-}"
SIOYEK_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/sioyek"
PREFS_FILE="$SIOYEK_DIR/prefs_user.config"
BEGIN_MARKER="# >>> omarchy-theme >>>"
END_MARKER="# <<< omarchy-theme <<<"

resolve_colors_file() {
  local candidate theme_dir

  for candidate in \
    "${THPM_COLORS_FILE_RESOLVED:-}" \
    "$HOME/.local/state/omarchy/current/theme/colors.toml" \
    "$HOME/.config/omarchy/current/theme/colors.toml"; do
    [[ -n "$candidate" && -f "$candidate" ]] && { printf '%s\n' "$candidate"; return 0; }
  done

  [[ -n "$THEME_SLUG" ]] || return 1
  for theme_dir in \
    "$HOME/.config/omarchy/themes/$THEME_SLUG" \
    "${OMARCHY_PATH:-/usr/share/omarchy}/themes/$THEME_SLUG"; do
    [[ -f "$theme_dir/colors.toml" ]] && { printf '%s\n' "$theme_dir/colors.toml"; return 0; }
  done

  return 1
}

colors_file="$(resolve_colors_file)" || {
  echo "sioyek theme hook: no colors.toml found, skipping"
  exit 0
}

declare -A colors=()
while IFS='=' read -r key value; do
  key="${key//[[:space:]]/}"
  [[ -n "$key" ]] || continue
  [[ "$value" =~ \#([0-9a-fA-F]{6}) ]] || continue
  colors["$key"]="${BASH_REMATCH[1]}"
done < "$colors_file"

# First key that exists in colors.toml, or empty.
hex() {
  local key
  for key in "$@"; do
    if [[ -n "${colors[$key]:-}" ]]; then
      printf '%s' "${colors[$key]}"
      return 0
    fi
  done
}

# "#1e1e2e" -> "0.118 0.118 0.180" (Sioyek's expected 0-1 RGB floats).
rgb() {
  local h="${1:-000000}"
  [[ "$h" =~ ^[0-9a-fA-F]{6}$ ]] || h="000000"
  awk -v r="$((16#${h:0:2}))" -v g="$((16#${h:2:2}))" -v b="$((16#${h:4:2}))" \
    'BEGIN { printf "%.3f %.3f %.3f", r / 255, g / 255, b / 255 }'
}

theme_label="${THEME_SLUG:-}"
if [[ -z "$theme_label" && -f "$HOME/.local/state/omarchy/current/theme.name" ]]; then
  theme_label="$(< "$HOME/.local/state/omarchy/current/theme.name")"
fi
theme_label="${theme_label:-$(basename "$(dirname "$colors_file")")}"

mode="$(awk -F= '/^[[:space:]]*mode[[:space:]]*=/{gsub(/[^a-zA-Z]/, "", $2); print tolower($2)}' "$colors_file")"

bg="$(hex background bg)";                              bg="${bg:-1e1e2e}"
fg="$(hex foreground fg)";                              fg="${fg:-cdd6f4}"
dark_bg="$(hex darker_background dark_background)";     dark_bg="${dark_bg:-$bg}"
lighter_bg="$(hex lighter_background selection)";       lighter_bg="${lighter_bg:-$bg}"
selection="$(hex selection selection_background)";      selection="${selection:-$lighter_bg}"
muted="$(hex muted dark_foreground color8)";            muted="${muted:-585b70}"

red="$(hex red color1)";                                red="${red:-f38ba8}"
green="$(hex green color2)";                            green="${green:-a6e3a1}"
yellow="$(hex yellow color3)";                          yellow="${yellow:-f9e2af}"
blue="$(hex blue color4)";                              blue="${blue:-89b4fa}"
magenta="$(hex magenta color5)";                        magenta="${magenta:-f5c2e7}"
cyan="$(hex cyan color6)";                              cyan="${cyan:-94e2d5}"
orange="$(hex orange bright_yellow)";                   orange="${orange:-$yellow}"
brown="$(hex brown)";                                   brown="${brown:-$yellow}"

bright_red="$(hex bright_red color9)";                  bright_red="${bright_red:-$red}"
bright_green="$(hex bright_green color10)";             bright_green="${bright_green:-$green}"
bright_yellow="$(hex bright_yellow color11)";           bright_yellow="${bright_yellow:-$yellow}"
bright_blue="$(hex bright_blue color12)";               bright_blue="${bright_blue:-$blue}"
bright_magenta="$(hex bright_magenta color13)";         bright_magenta="${bright_magenta:-$magenta}"
bright_cyan="$(hex bright_cyan color14)";               bright_cyan="${bright_cyan:-$cyan}"

# Highlight palette: reuses the theme's accents in order.
palette=(
  "$red" "$green" "$yellow" "$blue" "$magenta" "$cyan" "$orange" "$brown"
  "$bright_red" "$bright_green" "$bright_yellow" "$bright_blue"
  "$bright_magenta" "$bright_cyan"
)
palette_letters=abcdefghijklmnopqrstuvwxyz

palette_lines=""
for (( i = 0; i < ${#palette_letters}; i++ )); do
  color="${palette[$(( i % ${#palette[@]} ))]}"
  palette_lines+="highlight_color_${palette_letters:i:1}	$(rgb "$color")"$'\n'
done

build_block() {
  cat <<EOF
$BEGIN_MARKER
# Generated from "$theme_label" by the Omarchy sioyek hook.
# Everything outside these markers is yours; this block is rewritten on every
# theme change.

# Application background (the area around the PDF pages)
background_color	$(rgb "$bg")

# Colours used while dark mode (toggle_dark_mode) is active
dark_mode_background_color	$(rgb "$dark_bg")
dark_mode_contrast	0.8

# Selection / search / link / synctex highlights
text_highlight_color	$(rgb "$selection")
search_highlight_color	$(rgb "$yellow")
link_highlight_color	$(rgb "$blue")
synctex_highlight_color	$(rgb "$magenta")
visual_mark_color	$(rgb "$fg") 0.20

# Status bar
status_bar_color	$(rgb "$lighter_bg")
status_bar_text_color	$(rgb "$fg")

# Used by toggle_custom_color
custom_background_color	$(rgb "$bg")
custom_text_color	$(rgb "$fg")

# Page separator line between pages
page_separator_color	$(rgb "$muted")

# Highlight palette (a-z)
${palette_lines%$'\n'}
$END_MARKER
EOF
}

mkdir -p "$SIOYEK_DIR"
tmp="$(mktemp "$SIOYEK_DIR/prefs_user.config.XXXXXX")"

{
  if [[ -f "$PREFS_FILE" ]]; then
    # Drop any previous managed block and trailing blank lines.
    awk -v b="$BEGIN_MARKER" -v e="$END_MARKER" '
      $0 == b { skip = 1; next }
      $0 == e { skip = 0; next }
      skip { next }
      { buf[++n] = $0 }
      END {
        last = n
        while (last > 0 && buf[last] == "") last--
        for (i = 1; i <= last; i++) print buf[i]
      }
    ' "$PREFS_FILE"
  else
    printf '# Sioyek user preferences (theme block managed by Omarchy)\n'
  fi
  printf '\n'
  build_block
} > "$tmp"

mv "$tmp" "$PREFS_FILE"

if command -v pgrep >/dev/null 2>&1 && pgrep -x sioyek >/dev/null 2>&1 &&
   command -v notify-send >/dev/null 2>&1; then
  notify-send "Sioyek" "Restart Sioyek to apply the '${THEME_SLUG:-current}' theme." 2>/dev/null || true
fi

echo "sioyek theme hook: applied '$theme_label' (mode=${mode:-dark}) from $colors_file"
