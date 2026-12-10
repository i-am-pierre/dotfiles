# Brewfile: hand-curated, top-level packages only.
#
# Homebrew installs each package's dependencies by itself, so they are
# not listed here (that is what made the old generated file so long).
#
# Usage:
#   brew bundle --file ~/.dotfiles/Brewfile                     # full set
#   HOMEBREW_DOTFILES_MINIMAL=1 brew bundle --file ~/.dotfiles/Brewfile  # core only
#
# install.sh --brewfile-small sets HOMEBREW_DOTFILES_MINIMAL=1 for you.
# (The HOMEBREW_ prefix matters: brew drops other environment variables
# before it reads this file.)
#
# Careful with cleanup: `brew bundle cleanup` removes everything that is
# not listed for the mode it runs in, so run it in the same mode you
# installed with.

minimal = ENV["HOMEBREW_DOTFILES_MINIMAL"] == "1"

# ------------------------------------------------------------------------------
# Core: installed in both modes
# ------------------------------------------------------------------------------

# Clone of cat(1) with syntax highlighting and Git integration
brew "bat"
# GNU File, Shell, and Text utilities
brew "coreutils"
# GNU awk utility
brew "gawk"
# GNU Privacy Guard (OpenPGP)
brew "gnupg"
# Improved top (interactive process viewer)
brew "htop"
# PAM module for reattaching to the user's GUI (Aqua) session
# (lets Touch ID for sudo work inside tmux; see scripts/enable_touchid_sudo.sh)
brew "pam-reattach"
# Pinentry for GPG on Mac
brew "pinentry-mac"
# Password generator
brew "pwgen"
# Organize software neatly under a single directory tree (e.g. /usr/local)
brew "stow"
# Terminal multiplexer
brew "tmux"
# Extremely fast Python package installer and resolver, written in Rust
brew "uv"
# Tool for managing your YubiKey configuration
brew "ykman"

# Move and resize windows using keyboard shortcuts or snap areas
cask "rectangle"
# Multiplayer code editor
cask "zed"

if minimal
  # ----------------------------------------------------------------------------
  # Minimal only: these were in the old Brewfile_small but not in the
  # full Brewfile. Kept as they were until reviewed.
  # ----------------------------------------------------------------------------

  # Vi 'workalike' with many additional features
  brew "vim"
  # Tool Command Language
  brew "tcl-tk"
  # GNU database manager
  brew "gdbm"
else
  # ----------------------------------------------------------------------------
  # Full set: everything else
  # ----------------------------------------------------------------------------

  # Simple, modern, secure file encryption
  brew "age"
  # Tool for generating GNU Standards-compliant Makefiles
  brew "automake"
  # Get a file from an HTTP, HTTPS or FTP server
  brew "curl"
  # Update of iperf: measures TCP, UDP, and SCTP bandwidth
  brew "iperf3"
  # Provides library functionality for FIDO U2F & FIDO 2.0, including USB
  brew "libfido2"
  # C library of Git core methods that is re-entrant and linkable
  brew "libgit2"
  # Generic library support script
  brew "libtool"
  # C library for manipulating Yubico one-time passwords
  brew "libyubikey"
  # Small build system for use with gyp or CMake
  brew "ninja"
  # Port scanning utility for large networks
  brew "nmap"
  # Package compiler and linker metadata toolkit
  brew "pkgconf"
  # Easily download, build, install, upgrade, and uninstall Python packages
  brew "python-setuptools"
  # Powerful, clean, object-oriented scripting language
  brew "ruby"
  # Static analysis and lint tool, for (ba)sh scripts
  brew "shellcheck"
  # Editor of encrypted files
  brew "sops"
  # Validating, recursive, caching DNS resolver
  brew "unbound"
  # Tools for the WireGuard secure network tunnel
  brew "wireguard-tools"
  # High-performance theorem prover
  brew "z3"

  # Application uninstaller
  cask "appcleaner"
  # E-books management software
  cask "calibre"
  # Anthropic's official Claude AI desktop app
  cask "claude"
  # Terminal-based AI coding assistant
  cask "claude-code"
  # Game client
  cask "gog-galaxy"
  # Open-source video transcoder
  cask "handbrake-app"
  # Homebrew's official GUI
  cask "homebrew-app"
  # System monitoring app
  cask "istat-menus"
  # Wallet desktop application to maintain multiple cryptocurrencies
  cask "ledger-wallet"
  # Automator software to start apps, run scripts or commands and more
  cask "lingon-pro"
  # Utility for My Fabulous Storyteller
  cask "luniistore"
  # Power management and monitoring for Apple Mx processors
  cask "mx-power-gadget"
  # Knowledge base that works on top of a local folder of plain text Markdown files
  cask "obsidian"
  # Get up and running with large language models locally
  cask "ollama-app"
  # Verify system files structure, run miscellaneous maintenance and more
  cask "onyx"
  # Virtual machines UI using QEMU
  cask "utm"
  # Multimedia player
  cask "vlc"
  # Menu bar app for USB-C cable diagnostics
  cask "whatcable"
  # Network monitoring and troubleshooting tool
  cask "wifiman"
  # Full-featured companion app to the YubiKey
  cask "yubico-authenticator"
end
