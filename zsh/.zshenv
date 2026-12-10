# ==============================================================================
# Zsh Environment File (.zshenv)
#
# Loaded for ALL zsh invocations:
# - interactive shells
# - non-interactive shells
# - scripts
# - cron / scp / automation
#
# Keep this file MINIMAL and SIDE-EFFECT FREE.
# ==============================================================================


# ==============================================================================
# XDG Base Directory Specification
# ==============================================================================

# User-specific configuration files
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

# User-specific data files
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

# User-specific non-essential cached data
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# User-specific state (history, logs): kept between runs, not config
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# ZSH base directories
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

# macOS Terminal.app: turn off Apple's per-window session save/restore
# (/etc/zshrc_Apple_Terminal). It writes $ZDOTDIR/.zsh_sessions/ and
# competes with the single shared history set up in .zshrc. Apple's script
# reads this variable, and documents setting it in .zshenv.
if [[ "$OSTYPE" == darwin* ]]; then
  export SHELL_SESSIONS_DISABLE=1
fi



# ==============================================================================
# Editor
# ==============================================================================

# Default editor used by CLI tools (git, crontab, visudo, etc.)
# Keep this lightweight and universally available
export EDITOR="${EDITOR:-nano}"

# VISUAL is set in .zprofile, only when zed is installed
