# ==============================================================================
# Zsh Login Shell Configuration (.zprofile)
#
# Purpose:
# - Login-time environment setup
# - PATH / MANPATH initialization
# - Platform-specific tooling (Homebrew, uv)
#
# This file runs ONLY for login shells.
# ==============================================================================

# ==============================================================================
# Ensure Zsh Runtime Directories Exist
# ==============================================================================

# Safe to create directories here (login shell only)
mkdir -p "$ZDOTDIR" \
         "$XDG_CACHE_HOME/zsh"

# ==============================================================================
# Homebrew Environment (macOS only)
# ==============================================================================

# Use OSTYPE instead of calling uname (faster, no subshell)
if [[ "$OSTYPE" == darwin* ]]; then
  # Apple Silicon Homebrew (preferred)
  if [[ -x /opt/homebrew/bin/brew ]]; then
    # brew shellenv sets PATH, MANPATH, INFOPATH correctly
    eval "$(/opt/homebrew/bin/brew shellenv)"

  # Intel Homebrew fallback
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi


# ==============================================================================
# User Executables (~/.local/bin)
# ==============================================================================

# uv puts tool entry points (uv tool install) and managed Pythons here.
# Do not add ~/.local/share/uv/tools/*/bin: those are private tool venvs,
# each with its own python, pip, etc. that would shadow the real ones.
# (N/) is a glob qualifier: expand only if it exists and is a directory,
# otherwise expand to nothing, so a missing dir never lands in PATH.
# Prepend so user-installed tools take precedence.
path=("$HOME"/.local/bin(N/) $path)


# ==============================================================================
# PATH Hygiene
# ==============================================================================

# Deduplicate PATH entries AFTER all modifications
# Zsh treats PATH as the array "path"
typeset -U path


# ==============================================================================
# Visual Editor
# ==============================================================================

# Set here (not in .zshenv) so PATH from brew shellenv is already in place.
# --wait makes zed block until the file is closed, which callers such as
# Ctrl-X Ctrl-E (edit-command-line) and crontab -e need.
# When zed is missing, VISUAL stays unset and tools fall back to $EDITOR.
if command -v zed >/dev/null 2>&1; then
  export VISUAL="zed --wait"
fi
