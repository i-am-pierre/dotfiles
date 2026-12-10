#!/bin/sh
# File: enable_touchid_sudo.sh
#
# Enable Touch ID for sudo on macOS 14 (Sonoma) or later.
#
# Writes /etc/pam.d/sudo_local. /etc/pam.d/sudo includes that file, and
# macOS keeps it across system updates (direct edits to /etc/pam.d/sudo
# are reset by updates). When pam-reattach is installed
# (brew "pam-reattach"), Touch ID also works inside tmux and screen.
#
# Safe to re-run: it only writes when the content would change.
#
# Usage:
#   scripts/enable_touchid_sudo.sh            write the file (asks for sudo)
#   scripts/enable_touchid_sudo.sh --dry-run  print what would be written

set -eu

PAM_LOCAL=/etc/pam.d/sudo_local
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

if [ "$(uname -s)" != "Darwin" ]; then
    echo "This script is for macOS only."
    exit 1
fi

if [ ! -f /etc/pam.d/sudo_local.template ]; then
    echo "This macOS has no sudo_local support (macOS 14 or later needed)."
    exit 1
fi

# pam-reattach lets pam_tid reach the GUI session from inside tmux/screen
REATTACH=""
for prefix in /opt/homebrew /usr/local; do
    if [ -f "$prefix/lib/pam/pam_reattach.so" ]; then
        REATTACH="$prefix/lib/pam/pam_reattach.so"
        break
    fi
done

TMP_FILE=$(mktemp)
trap 'rm -f "$TMP_FILE"' EXIT

{
    echo "# sudo_local: written by dotfiles scripts/enable_touchid_sudo.sh"
    echo "# Included from /etc/pam.d/sudo; survives macOS updates."
    if [ -n "$REATTACH" ]; then
        # ignore_ssh: do nothing in SSH sessions, where Touch ID cannot work
        echo "auth       optional       $REATTACH ignore_ssh"
    fi
    echo "auth       sufficient     pam_tid.so"
} > "$TMP_FILE"

if [ -f "$PAM_LOCAL" ] && cmp -s "$TMP_FILE" "$PAM_LOCAL"; then
    echo "Touch ID for sudo is already set up ($PAM_LOCAL is up to date)."
    exit 0
fi

if [ "$DRY_RUN" -eq 1 ]; then
    echo "Would write $PAM_LOCAL:"
    cat "$TMP_FILE"
    exit 0
fi

if [ -f "$PAM_LOCAL" ]; then
    BACKUP="$PAM_LOCAL.bak.$(date +%Y%m%d-%H%M%S)"
    sudo cp -p "$PAM_LOCAL" "$BACKUP"
    echo "Backed up the existing $PAM_LOCAL to $BACKUP"
fi

# Same owner and read-only mode as the other files in /etc/pam.d
sudo install -m 444 -o root -g wheel "$TMP_FILE" "$PAM_LOCAL"

if [ -n "$REATTACH" ]; then
    echo "Touch ID enabled for sudo (pam-reattach: works inside tmux too)."
else
    echo "Touch ID enabled for sudo."
    echo "For Touch ID inside tmux: brew install pam-reattach, then re-run."
fi
