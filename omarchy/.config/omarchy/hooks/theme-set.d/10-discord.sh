#!/usr/bin/env bash
# shellcheck disable=SC1091,SC2154
# shellcheck source=../lib/theme-env.sh
source "${THPM_THEME_ENV:-$HOME/.local/share/thpm/lib/theme-env.sh}"

theme_file="$THPM_CURRENT_THEME_DIR/vencord.theme.css"
theme_name_file="$THPM_THEME_NAME_FILE"
generated_file="$THPM_STATE_DIR/discord/vencord-base16.theme.css"
possible_paths=(
    "$HOME/.config/Vencord/themes"
    "$HOME/.config/vesktop/themes"
    "$HOME/.config/Equicord/themes"
    "$HOME/.config/equibop/themes"
    "$HOME/.config/legcord/themes"
    "$HOME/.config/rustcord/themes"
    "$HOME/.var/app/com.discordapp.Discord/config/Vencord/themes"
    "$HOME/.var/app/dev.vencord.Vesktop/config/vesktop/themes"
    "$HOME/.var/app/io.github.equicord.equibop/config/equibop/themes"
    "$HOME/.var/app/app.legcord.Legcord/config/legcord/themes"
)
possible_quick_css_paths=(
    "$HOME/.config/legcord/quickCss.css"
    "$HOME/.var/app/app.legcord.Legcord/config/legcord/quickCss.css"
)

theme_source_file() {
    local theme_name
    local source_dir

    [[ -f "$theme_name_file" ]] || return 1
    IFS= read -r theme_name < "$theme_name_file"
    [[ -n "$theme_name" ]] || return 1

    for source_dir in \
        "$HOME/.config/omarchy/themes/$theme_name" \
        "${OMARCHY_PATH:-$HOME/.local/share/omarchy}/themes/$theme_name"; do
        if [[ -f "$source_dir/vencord.theme.css" ]]; then
            printf '%s\n' "$source_dir/vencord.theme.css"
            return 0
        fi
    done

    return 1
}

create_dynamic_theme() {
    mkdir -p "$(dirname "$generated_file")"

    local c00="${primary_background:-111c18}"
    local c01; c01="$(extract_color "darker_background" "dark_bg" || true)"; c01="${c01:-$c00}"
    local c02; c02="$(extract_color "lighter_background" "selection" || true)"; c02="${c02:-$c00}"
    local c03; c03="$(extract_color "muted" "dark_fg" "color8" || true)"; c03="${c03:-53685B}"
    local c04; c04="$(extract_color "dark_foreground" "color7" || true)"; c04="${c04:-81B8A8}"
    local c05="${primary_foreground:-C1C497}"
    local c06; c06="$(extract_color "light_foreground" "bright_fg" || true)"; c06="${c06:-D6D5BC}"
    local c07; c07="$(extract_color "bright_foreground" "cursor" || true)"; c07="${c07:-F7E8B2}"
    local c08="${normal_red:-FF5345}"
    local c09; c09="$(extract_color "orange" "bright_yellow" || true)"; c09="${c09:-${normal_yellow:-E5C736}}"
    local c10="${normal_yellow:-E5C736}"
    local c11="${normal_green:-549e6a}"
    local c12="${normal_cyan:-2DD5B7}"
    local c13="${normal_blue:-${accent:-509475}}"
    local c14="${normal_magenta:-D2689C}"
    local c15; c15="$(extract_color "brown" "bright_yellow" || true)"; c15="${c15:-${normal_yellow:-E5C736}}"

    cat > "$generated_file" << EOF
/**
* @name Match System
* @author @bypass_
* @version 0.1.8
* @description Match your current system theme.
* @source https://github.com/imbypass/base16-Discord
**/

:root {
    --color00: #${c00};
    --color01: #${c01};
    --color02: #${c02};
    --color03: #${c03};
    --color04: #${c04};
    --color05: #${c05};
    --color06: #${c06};
    --color07: #${c07};
    --color08: #${c08};
    --color09: #${c09};
    --color10: #${c10};
    --color11: #${c11};
    --color12: #${c12};
    --color13: #${c13};
    --color14: #${c14};
    --color15: #${c15};

    --base00: var(--color00);
    --base01: color-mix(in srgb, var(--color00) 100%, white);
    --base02: color-mix(in srgb, var(--color00) 90%, white);
    --base03: color-mix(in srgb, var(--color00) 80%, white);
    --base04: color-mix(in srgb, var(--color00) 70%, white);
    --base05: var(--color05);
    --base06: color-mix(in srgb, var(--color05) 75%, white);
    --base07: color-mix(in srgb, var(--color05) 70%, white);
    --base08: var(--color08);
    --base09: var(--color09);
    --base0A: var(--color10);
    --base0B: var(--color11);
    --base0C: var(--color12);
    --base0D: var(--color13);
    --base0E: var(--color14);
    --base0F: var(--color15);
}
EOF

    local base_css="$HOME/.config/omarchy/themed/discord-base.css"
    if [[ -f "$base_css" ]]; then
        cat "$base_css" >> "$generated_file"
    fi
}

install_theme() {
    local source_file="$1"
    local path file

    for path in "${possible_paths[@]}"; do
        if [[ -d "$path" ]]; then
            cp --remove-destination -f "$source_file" "$path/vencord.theme.css"

            for file in "$path"/*; do
                if [[ -f "$file" ]]; then
                    touch "$file"
                fi
            done
        fi
    done

    for path in "${possible_quick_css_paths[@]}"; do
        if [[ -f "$path" ]] || [[ -d "$(dirname "$path")" ]]; then
            cp --remove-destination -f "$source_file" "$path"
        fi
    done
}

source_file="$(theme_source_file || true)"

if [[ -n "$source_file" ]]; then
    cp -f "$source_file" "$theme_file"
    install_theme "$source_file"
else
    create_dynamic_theme
    install_theme "$generated_file"
fi
success "Discord theme updated!"
exit 0
