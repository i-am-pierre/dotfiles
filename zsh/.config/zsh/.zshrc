# ==============================================================================
# History Configuration
# ==============================================================================

# These are shell variables, not exported: only zsh reads them, and an
# exported HISTFILE would be inherited by other shells (e.g. bash).

# Location of the history file
# History is state, not config: keep it under XDG_STATE_HOME, out of the
# (stowed) config dir, so it can never end up inside the dotfiles repo
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"

# Number of commands kept in memory during a session
HISTSIZE=20000

# Number of commands saved to disk
SAVEHIST=20000

# Save history with timestamps
setopt EXTENDED_HISTORY

# Do not record commands starting with a space (useful for secrets)
setopt HISTIGNORESPACE

# Share history between all running zsh sessions: each command is
# appended to the file as soon as it runs, and other sessions read it in.
# This covers APPEND_HISTORY and INC_APPEND_HISTORY; the zsh manual says
# INC_APPEND_HISTORY should be off when SHARE_HISTORY is on.
setopt SHAREHISTORY

# When trimming history, expire duplicate entries first
setopt HIST_EXPIRE_DUPS_FIRST

# Do not show duplicate results during history search (Ctrl-R)
setopt HIST_FIND_NO_DUPS

# Remove unnecessary blanks from history entries
setopt HIST_REDUCE_BLANKS


# ==============================================================================
# Core Shell Behavior
# ==============================================================================

# Allow changing directories by typing the directory name only
# Example: `Documents` instead of `cd Documents`
setopt AUTOCD

# Require confirmation before running dangerous glob deletes like `rm *`
setopt RM_STAR_WAIT


# ==============================================================================
# Prompt and Version Control (Git) Information
# ==============================================================================

# Load Zsh helper for managing multiple precmd hooks safely
autoload -Uz add-zsh-hook

# Load vcs_info for lightweight VCS (Git) prompt integration
autoload -Uz vcs_info

# Only probe for Git. By default vcs_info tries every backend it knows
# (svn, hg, bzr, ...) before each prompt.
zstyle ':vcs_info:*' enable git

# Configure Git branch display format
# %b = branch name
# %F{red} = red foreground color
zstyle ':vcs_info:git:*' formats '(%F{red}%b%f)'

# Register vcs_info to run before each prompt display
add-zsh-hook precmd vcs_info

# Allow parameter expansion inside PROMPT
setopt PROMPT_SUBST

# Prompt layout:
# [user@host] current_path (git_branch)
# >
PROMPT='[%F{green}%n@%m%f] %F{cyan}%~%f ${vcs_info_msg_0_}
> '

# ==============================================================================
# ZLE Widgets (interactive shells only)
# ==============================================================================
if [[ -o interactive ]]; then

  # Load the widget that opens the current command in $EDITOR
  autoload -Uz edit-command-line
  zle -N edit-command-line
  bindkey '^X^E' edit-command-line

  # Enable "magic space"
  bindkey ' ' magic-space

  # ----------------------------------------------------------------------------
  # Empty Enter → ls
  # ----------------------------------------------------------------------------
  function zle-empty-enter-ls() {
    if [[ -n "${BUFFER//[[:space:]]/}" ]]; then
      zle accept-line
      return
    fi

    zle -I
    # Aliases are not expanded here, so pick the colour flag explicitly.
    # GNU ls (Linux): --color=auto. BSD ls (macOS, FreeBSD): -G.
    # (On GNU ls, -G means --no-group, not colour.)
    if [[ "$OSTYPE" == linux* ]]; then
      command ls --color=auto
    else
      command ls -G
    fi
  }

  zle -N zle-empty-enter-ls
  bindkey -r '^M'
  bindkey '^M' zle-empty-enter-ls

fi

# ==============================================================================
# Completion System (XDG-compliant)
# ==============================================================================

# Add a custom completions directory before the default ones
# Useful for manually installed or project-specific completions
fpath=(
  "$ZDOTDIR/completions"
  $fpath
)

# uv / uvx completions
# Homebrew's uv ships _uv and _uvx in its site-functions dir, which
# brew shellenv already puts on fpath, so nothing to do when brew exists.
# Without brew (e.g. uv from the standalone installer on Debian/FreeBSD),
# generate them once into the completions dir above. To refresh them after
# a uv upgrade, delete the two files and open a new shell.
if ! command -v brew >/dev/null 2>&1 && command -v uv >/dev/null 2>&1; then
  mkdir -p "$ZDOTDIR/completions"
  [[ -f "$ZDOTDIR/completions/_uv" ]] ||
    uv --generate-shell-completion zsh > "$ZDOTDIR/completions/_uv"
  if command -v uvx >/dev/null 2>&1 && [[ ! -f "$ZDOTDIR/completions/_uvx" ]]; then
    uvx --generate-shell-completion zsh > "$ZDOTDIR/completions/_uvx"
  fi
fi

# Load Zsh completion system
autoload -Uz compinit

# Define completion dump location following XDG spec
# Falls back safely if XDG_CACHE_HOME is not set
ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"

# Ensure the parent directory exists (test first: mkdir is an external command)
[[ -d "${ZSH_COMPDUMP:h}" ]] || mkdir -p "${ZSH_COMPDUMP:h}"

# Initialize completions using the specified dump file.
# A full compinit runs the compaudit security check and rescans fpath,
# which is the slow part. Do that at most once a day (or when the dump is
# missing); otherwise -C trusts the existing dump.
# The glob qualifier (N.mh+24) matches the dump only if it is a plain file
# modified more than 24 hours ago; N makes it expand to nothing otherwise.
# After installing a new completion, run `compinit -d "$ZSH_COMPDUMP"`
# (or delete the dump) to pick it up before the daily check does.
_stale_compdump=( "$ZSH_COMPDUMP"(N.mh+24) )
if [[ ! -f "$ZSH_COMPDUMP" ]] || (( ${#_stale_compdump} )); then
  compinit -d "$ZSH_COMPDUMP"
  # compinit leaves the dump untouched when nothing changed; touch it so the
  # next full check is a day from now, not on every shell
  touch "$ZSH_COMPDUMP"
else
  compinit -C -d "$ZSH_COMPDUMP"
fi
unset _stale_compdump


# ==============================================================================
# GPG / age / sops Compatibility
# ==============================================================================

# Export the current TTY for GPG
# Required for correct pinentry behavior in terminal sessions
# $TTY is set by zsh itself, so this avoids forking the external tty command
export GPG_TTY="$TTY"


# ==============================================================================
# Tool-Specific Environment Variables
# ==============================================================================

# Configure bat (cat replacement) theme if installed
# Visual Studio Dark+ matches most modern editors
if command -v bat &>/dev/null; then
  export BAT_THEME="Visual Studio Dark+"
fi

# ==============================================================================
# Brew
# ==============================================================================
if command -v brew &>/dev/null; then
  # Force download via HTTPS only (already default, but explicit)
  export HOMEBREW_NO_INSECURE_REDIRECT=1
fi

# ==============================================================================
# Aliases
# ==============================================================================

# Load aliases from a separate file if present
# Keeps this file clean and focused
[[ -f "$ZDOTDIR/.aliases" ]] && source "$ZDOTDIR/.aliases"
