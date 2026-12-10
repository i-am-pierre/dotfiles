# dotfiles

My shell and tool configuration for macOS (main platform), Debian and
FreeBSD. Config files live in this repo and are symlinked into `$HOME`
with [GNU Stow](https://www.gnu.org/software/stow/). Zsh follows the
XDG base directory layout, and Python tooling is managed with
[uv](https://docs.astral.sh/uv/).

## What is in here

| Folder / file | Linked to | What it is |
|---|---|---|
| `zsh/` | `~/.zshenv`, `~/.config/zsh/` | `.zshenv`, `.zprofile`, `.zshrc`, `.aliases` |
| `git/` | `~/.config/git/` | `config` and the global `ignore` file |
| `tmux/` | `~/.tmux.conf` | tmux config |
| `vim/` | `~/.vimrc` | vim config |
| `zed/` | `~/.config/zed/` | Zed settings, keymap and tasks |
| `install.sh` | | bootstrap script (all platforms) |
| `Brewfile` | | Homebrew packages (macOS) |
| `scripts/macOS.sh` | | macOS defaults (Finder, Dock, hot corners) |
| `scripts/enable_touchid_sudo.sh` | | Touch ID for `sudo` (macOS) |

Each top-level folder (`zsh`, `git`, ...) is a Stow package: its
contents mirror where the files go in `$HOME`.

## macOS setup

### 1. Install the Apple Command Line Tools

```zsh
xcode-select --install
```

### 2. Clone the repository

```zsh
git clone https://github.com/i-am-pierre/dotfiles.git ~/.dotfiles
```

### 3. Run the installer

```zsh
~/.dotfiles/install.sh
```

Options:

- `--brewfile` (default): install the full Homebrew package set
- `--brewfile-small`: install the core set only (shell tools, vim,
  GPG, YubiKey, Rectangle, Zed)
- `--no-brewfile`: skip Homebrew packages

What it does, in order:

1. Installs Homebrew if it is missing, then the packages from the
   `Brewfile`.
2. Runs `scripts/macOS.sh` to apply Finder and Dock settings.
3. Moves aside any existing file that would block a symlink (for
   example a `settings.json` that Zed created on first launch) into
   `~/.dotfiles-backup/<date-time>/`.
4. Links every package into `$HOME` with `stow --no-folding`, so
   directories such as `~/.config/zsh` stay real directories and only
   the files inside are links.
5. Makes zsh the login shell if it is not already.

The script is safe to run again: it skips what is already done, and a
second run backs up nothing.

### 4. Start a new login shell

```zsh
exec zsh -l
```

### 5. (Optional) Touch ID for sudo

```zsh
~/.dotfiles/scripts/enable_touchid_sudo.sh
```

This writes `/etc/pam.d/sudo_local` (macOS 14 or later), which survives
macOS updates. With `pam-reattach` installed (it is in the `Brewfile`),
Touch ID also works inside tmux. Use `--dry-run` to see the file first.

### 6. Set up SSH and GPG keys

Follow the YubiKey guide: https://github.com/drduh/YubiKey-Guide

### 7. Python with uv

uv installs Python versions and command-line tools without touching the
system Python:

```zsh
uv python install            # latest Python
uv tool install ruff         # a CLI tool, linked into ~/.local/bin
uv init my-project           # a new project with its own environment
```

`~/.local/bin` is on `PATH` (set in `.zprofile`).

### 8. (Optional) Switch the Git remote to SSH

```zsh
git -C ~/.dotfiles remote set-url origin git@github.com:i-am-pierre/dotfiles.git
```

## Where things live

| What | Path |
|---|---|
| Zsh config (`ZDOTDIR`) | `~/.config/zsh/` |
| Zsh history | `~/.local/state/zsh/history` |
| Completion cache | `~/.cache/zsh/zcompdump` |
| Extra completions (machine-local) | `~/.config/zsh/completions/` |
| Git config and global ignore | `~/.config/git/config`, `~/.config/git/ignore` |
| Files moved aside by `install.sh` | `~/.dotfiles-backup/` |

## Updating

```zsh
git -C ~/.dotfiles pull
~/.dotfiles/install.sh --no-brewfile
exec zsh                               # or: zr
```

`install.sh --no-brewfile` refreshes the links (adding new files and
removing links to deleted ones). On macOS it also re-applies
`scripts/macOS.sh`, which restarts the Dock and Finder.

## Homebrew tips

Install or update everything in the `Brewfile`:

```zsh
brew bundle --file ~/.dotfiles/Brewfile
```

Core set only:

```zsh
HOMEBREW_DOTFILES_MINIMAL=1 brew bundle --file ~/.dotfiles/Brewfile
```

The `Brewfile` is hand-curated: it lists only packages I want, not
their dependencies (Homebrew installs those by itself). To add a
package, `brew install` it and add one line to the `Brewfile`. Do not
regenerate the file with `brew bundle dump`, which would list every
dependency again.

To remove packages that are not in the `Brewfile` (check the list
first, and use the same mode you installed with):

```zsh
brew bundle cleanup --file ~/.dotfiles/Brewfile           # show what would go
brew bundle cleanup --file ~/.dotfiles/Brewfile --force   # remove it
```

## Troubleshooting

Completions missing or stale (for example after installing a new tool):

```zsh
rm ~/.cache/zsh/zcompdump
exec zsh
```

Leftovers from older setups that are no longer used:

- `~/.zsh_history`, `~/.zsh_sessions/`: from the macOS default zsh setup
- `~/.config/zsh/.zsh_sessions/`: Terminal.app session files (now turned off)
- `~/.config/zsh/.zsh_history`: the old history location. Move it
  instead of deleting it:

  ```zsh
  mkdir -p ~/.local/state/zsh && mv -n ~/.config/zsh/.zsh_history ~/.local/state/zsh/history
  ```

---

## GNU/Linux (Debian or Ubuntu)

### 1. Install Git

```sh
sudo apt update && sudo apt install -y git
```

### 2. Clone and install

```sh
git clone https://github.com/i-am-pierre/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

This installs `bat git pwgen stow tmux vim zsh` with apt, links the
dotfiles and makes zsh the login shell.

### 3. (Optional) Install uv

See https://docs.astral.sh/uv/getting-started/installation/. Without
Homebrew, the shell generates uv's completions once into
`~/.config/zsh/completions/`.

### 4. Log out and back in

This applies the new login shell.

### 5. (Optional) Switch the Git remote to SSH

```sh
git -C ~/.dotfiles remote set-url origin git@github.com:i-am-pierre/dotfiles.git
```

---

## FreeBSD

`install.sh` uses `sudo`, so your user must be in the `wheel` group.

### 0. Add your user to the wheel group and configure sudo (as root)

```sh
pkg install -y sudo
pw groupmod wheel -m <your-username>
visudo
```

Uncomment this line to allow members of the wheel group to use sudo:

```
%wheel ALL=(ALL:ALL) ALL
```

### 1. Install Git

```sh
sudo pkg update && sudo pkg install -y git
```

### 2. Clone and install

```sh
git clone https://github.com/i-am-pierre/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

### 3. Log out and back in

This applies the new login shell.

### 4. (Optional) Switch the Git remote to SSH

```sh
git -C ~/.dotfiles remote set-url origin git@github.com:i-am-pierre/dotfiles.git
```
