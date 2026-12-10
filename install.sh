#!/bin/sh
# File: install.sh
#
# Bootstrap this dotfiles repo on macOS, Debian or FreeBSD.
# Safe to re-run: each step checks what is already in place.

# -e: stop at the first failing command. -u: an unset variable is an error.
set -eu

# Define package list (Debian / FreeBSD)
PKG_LIST="bat git pwgen stow tmux vim zsh"

# Stow packages (top-level folders of this repo) linked into $HOME
STOW_PACKAGES="git tmux vim zsh zed"

# Get Current directory (the dotfiles repo root), with symlinks resolved
# so it can be compared with resolved link targets below
MY_DOT_DIR=$(cd "$(dirname "$0")" && pwd -P)

# Optional: allow selecting a Brewfile variant or skipping it
BREWFILE_OPTION=${1:-}

# One Brewfile for both variants: HOMEBREW_DOTFILES_MINIMAL=1 makes it
# install the core set only (see the top of the Brewfile)
BREWFILE_PATH="$MY_DOT_DIR/Brewfile"
BREW_MINIMAL=0

case "$BREWFILE_OPTION" in
    --brewfile-small)
        BREW_MINIMAL=1
        ;;
    --no-brewfile)
        BREWFILE_PATH=""
        ;;
    ""|--brewfile)
        ;;
    *)
        echo "Invalid option: $BREWFILE_OPTION"
        echo "Usage: $0 [--brewfile | --brewfile-small | --no-brewfile]"
        exit 1
        ;;
esac

# Function to install packages
install_packages() {
    PACKAGE_MANAGER=$1
    shift
    echo "### You are using $PACKAGE_MANAGER"

    if command -v "$PACKAGE_MANAGER" >/dev/null 2>&1; then
        # PKG_LIST is unquoted on purpose: one argument per package
        if [ "$PACKAGE_MANAGER" = "apt" ]; then
            # shellcheck disable=SC2086
            sudo "$PACKAGE_MANAGER" update && sudo "$PACKAGE_MANAGER" install -y $PKG_LIST
        elif [ "$PACKAGE_MANAGER" = "pkg" ]; then
            # shellcheck disable=SC2086
            sudo "$PACKAGE_MANAGER" update -f && sudo "$PACKAGE_MANAGER" install -y $PKG_LIST
        else
            echo "### Unsupported package manager: $PACKAGE_MANAGER"
            exit 1
        fi
    else
        echo "### $PACKAGE_MANAGER not found. Please install it."
        exit 1
    fi
}

# Detect platform
MY_OS=$(uname -s)

case "$MY_OS" in
    Linux)
        install_packages apt
        ;;
    FreeBSD)
        install_packages pkg
        ;;
    Darwin)
        echo "### You are using macOS"

        if ! command -v brew >/dev/null 2>&1; then
            echo "### Installing Homebrew"
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || {
                echo "Failed to install Homebrew"
                exit 1
            }
        fi

        echo "### Adding brew to PATH temporarily"
        eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"

        if [ -n "$BREWFILE_PATH" ]; then
            if [ "$BREW_MINIMAL" -eq 1 ]; then
                echo "### Installing the core set from $BREWFILE_PATH"
            else
                echo "### Installing the full set from $BREWFILE_PATH"
            fi
            # --verbose: show each download and install step, not just one
            # line per Brewfile entry (dependencies install silently otherwise)
            HOMEBREW_DOTFILES_MINIMAL=$BREW_MINIMAL brew bundle --verbose --file "$BREWFILE_PATH"
        else
            echo "### Skipping brew bundle (per user choice)"
        fi

        echo "### Running macOS-specific script"
        # Run it with bash as its own process (it is a bash script, and this
        # one is sh): its variables, exits and errors cannot leak into here
        if [ -f "$MY_DOT_DIR/scripts/macOS.sh" ]; then
            bash "$MY_DOT_DIR/scripts/macOS.sh" || {
                echo "Failed to run macOS.sh"
                exit 1
            }
        fi
        ;;
    *)
        echo "### You are using an unsupported OS: $MY_OS"
        exit 1
        ;;
esac

# Print the physical path a file or link in $HOME really points to, so we
# can tell whether it already belongs to this repo (directly, or through a
# symlinked parent directory).
resolve_path() {
    rp_dir=$(cd "$(dirname "$1")" && pwd -P) || return 0
    if [ -L "$1" ]; then
        rp_link=$(readlink "$1")
        case "$rp_link" in
            /*) ;;
            *) rp_link="$rp_dir/$rp_link" ;;
        esac
        if rp_ldir=$(cd "$(dirname "$rp_link")" 2>/dev/null && pwd -P); then
            echo "$rp_ldir/$(basename "$rp_link")"
        else
            echo "$rp_link"
        fi
    else
        echo "$rp_dir/$(basename "$1")"
    fi
}

# Stow refuses to replace files it does not own. Before linking, move any
# such file out of the way: a regular file (for example a settings.json an
# app created on first launch), or a symlink pointing somewhere else.
# Files already linked into this repo are left alone. Backups go to
# ~/.dotfiles-backup/<date-time>/, keeping their path relative to $HOME.
backup_conflicts() {
    backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
    for pkg in $STOW_PACKAGES; do
        # A folded directory from an older stow run (for example ~/.config
        # as a symlink into this repo) is ours: remove just that link so
        # stow --no-folding can create a real directory there. find lists
        # parents before children, so the outermost link goes first.
        (cd "$MY_DOT_DIR/$pkg" && find . -mindepth 1 -type d -print) |
        while IFS= read -r rel; do
            rel=${rel#./}
            target="$HOME/$rel"
            [ -L "$target" ] || continue
            case "$(resolve_path "$target")" in
                "$MY_DOT_DIR"/*)
                    rm "$target"
                    echo "### Removed folded directory link $target"
                    ;;
            esac
        done
        (cd "$MY_DOT_DIR/$pkg" && find . \( -type f -o -type l \) ! -name .DS_Store -print) |
        while IFS= read -r rel; do
            rel=${rel#./}
            target="$HOME/$rel"
            # Nothing there (not even a dangling link): nothing to back up
            if [ ! -e "$target" ] && [ ! -L "$target" ]; then
                continue
            fi
            case "$(resolve_path "$target")" in
                "$MY_DOT_DIR"/*) continue ;;
            esac
            mkdir -p "$backup_dir/$(dirname "$rel")"
            mv "$target" "$backup_dir/$rel"
            echo "### Backed up $target to $backup_dir/$rel"
        done
    done
}

echo "### Creating symlinks using Stow"
if command -v stow >/dev/null 2>&1; then
    backup_conflicts
    # --no-folding: link files one by one and create real directories, so
    #   ~/.config/<app> never becomes a symlink into this repo (apps would
    #   then write their own files into the repo).
    # --restow: refresh links on a re-run and drop links to removed files.
    # -d: the stow directory is this repo, wherever the script is run from.
    # STOW_PACKAGES is unquoted on purpose: one argument per package.
    # shellcheck disable=SC2086
    stow --no-folding --restow --ignore='\.DS_Store' -v \
        -d "$MY_DOT_DIR" -t "$HOME" $STOW_PACKAGES || {
        echo "Failed to stow dotfiles"
        exit 1
    }
else
    echo "Stow not found. Please install it."
fi

CURRENT_SHELL=$(basename "${SHELL:-}")
ZSH_PATH=$(command -v zsh)

if [ "$CURRENT_SHELL" != "$(basename "$ZSH_PATH")" ]; then
    echo "### Changing default shell to Zsh"
    chsh -s "$ZSH_PATH" "${USER:-$(id -un)}" || {
        echo "Failed to update shell to zsh"
        exit 1
    }
else
    echo "### Zsh is already the default shell"
fi

echo "### Installation completed!"
echo "### ➜ Run 'exec zsh -l' or restart your terminal to use zsh now."
