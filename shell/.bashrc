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

# Machine-local overrides (not tracked in dotfiles)
[ -f "$HOME/.bashrc.local" ] && source "$HOME/.bashrc.local"
