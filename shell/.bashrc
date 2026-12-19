# If not running interactively, don't do anything (leave this at the top of this file)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions
# (don't mess with these directly, just overwrite them here!)
# /etc/omarchy.conf is written by omarchy-dev-link. When absent, force the
# package default instead of preserving a stale inherited dev-link value before
# we decide which rc file to source.
if [[ -f /etc/omarchy.conf ]]; then
  source /etc/omarchy.conf
  export OMARCHY_PATH="${OMARCHY_PATH:-/usr/share/omarchy}"
else
  export OMARCHY_PATH=/usr/share/omarchy
fi
source "$OMARCHY_PATH/default/bash/rc"

# Add your own exports, aliases, and functions here.
#
# Make an alias for invoking commands you use constantly
# alias p='python'

export PATH="$HOME/.local/bin:$PATH"

export PATH="$HOME/.config/emacs/bin:$PATH"
alias ec="emacsclient -t -a ''"

# Make nvim the default editor everywhere. Sudoedit (and `sudo -e`) only
# passes SUDO_EDITOR/VISUAL/EDITOR through from the invoking user, so all
# three are set explicitly.
export EDITOR="nvim"
export VISUAL="nvim"
export SUDO_EDITOR="nvim"
#
#

alias dotfiles='cd "$HOME/Projects/dotfiles"'

alias inp='wl-paste > inp'

# OpenClaw Completion
[ -f "$HOME/.openclaw/completions/openclaw.bash" ] && source "$HOME/.openclaw/completions/openclaw.bash"

# --- MED Lab: auto-start Jupyter Lab when cd'ing into the project ---
# Bash has no chpwd hook, so watch $PWD from PROMPT_COMMAND (also catches
# `z`, pushd, cd -, ...). Only fires on entering the project tree, so a
# manual `med_jupyter_stop` while inside won't be undone on the next prompt.
if [[ -z "${_MED_AUTOSTART_INSTALLED:-}" ]]; then
  export _MED_AUTOSTART_INSTALLED=1
  _MED_PROJECT="$HOME/Projects/MED/MED-Lab-project"
  _MED_JUPYTER_INSIDE=0
  _med_jupyter_hook() {
    case "$PWD/" in
      "$_MED_PROJECT"/*)
        if [[ "$_MED_JUPYTER_INSIDE" == "0" && -x "$_MED_PROJECT/scripts/jupyter-lab.sh" ]]; then
          _MED_JUPYTER_INSIDE=1
          "$_MED_PROJECT/scripts/jupyter-lab.sh" start || true
        fi
        ;;
      *) _MED_JUPYTER_INSIDE=0 ;;
    esac
    return 0
  }
  med_jupyter_stop()   { "$_MED_PROJECT/scripts/jupyter-lab.sh" stop; }
  med_jupyter_status() { "$_MED_PROJECT/scripts/jupyter-lab.sh" status; }
  if [[ "$(declare -p PROMPT_COMMAND 2>/dev/null)" == "declare -a"* ]]; then
    PROMPT_COMMAND+=("_med_jupyter_hook")
  elif [[ "${PROMPT_COMMAND:-}" != *"_med_jupyter_hook"* ]]; then
    PROMPT_COMMAND="_med_jupyter_hook${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
  fi
fi
