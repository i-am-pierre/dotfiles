# dotfiles

My shell and tool configuration for macOS (main platform), Debian and
FreeBSD. The config files live in this repo and are symlinked into
`$HOME` with [GNU Stow](https://www.gnu.org/software/stow/). Zsh
follows the XDG base directory layout, and Python tooling is managed
with [uv](https://docs.astral.sh/uv/).

## What is in here

Each top-level folder is a Stow package: its contents mirror where the
files go in `$HOME`.

| Package | Linked to | Contents |
|---|---|---|
| `zsh/` | `~/.zshenv`, `~/.config/zsh/` | `.zshenv`, `.zprofile`, `.zshrc`, `.aliases` |
| `git/` | `~/.config/git/` | `config` and the global `ignore` file |
| `tmux/` | `~/.tmux.conf` | tmux config |
| `vim/` | `~/.vimrc` | vim config |
| `zed/` | `~/.config/zed/` | Zed settings, keymap and tasks |

Scripts and package lists:

| File | What it does |
|---|---|
| `install.sh` | Bootstrap script (macOS, Debian, FreeBSD) |
| `Brewfile` | Homebrew packages (macOS), full or core set |
| `scripts/macOS.sh` | macOS defaults: Finder, Dock, hot corners |
| `scripts/enable_touchid_sudo.sh` | Touch ID for `sudo` (macOS 14 or later) |

## Install

### 1. Prerequisites

**macOS:** install the Apple Command Line Tools (they include Git):

```zsh
xcode-select --install
```

**Debian or Ubuntu:** install Git:

```sh
sudo apt update && sudo apt install -y git
```

**FreeBSD:** `install.sh` uses `sudo`, so as root install it, add your
user to the `wheel` group, and allow that group in `visudo`:

```sh
pkg install -y sudo git
pw groupmod wheel -m <your-username>
visudo    # uncomment: %wheel ALL=(ALL:ALL) ALL
```

### 2. Clone and run the installer

Clone over HTTPS (works on a fresh machine, no keys needed):

```sh
git clone https://github.com/i-am-pierre/dotfiles.git ~/.dotfiles
```

Or over SSH, if your SSH key (or YubiKey) is already set up:

```sh
git clone git@github.com:i-am-pierre/dotfiles.git ~/.dotfiles
```

Then run the installer:

```sh
~/.dotfiles/install.sh
```

What it does:

1. Installs packages:
   - macOS: Homebrew if it is missing, then the `Brewfile`, then
     `scripts/macOS.sh` (Finder and Dock settings; it restarts both).
   - Debian / FreeBSD: `bat git pwgen stow tmux vim zsh` with `apt` or
     `pkg`. On Debian, `bat` is installed as `batcat`; `.aliases` maps
     `bat` to it.
2. Moves aside any existing file that would block a link (for example
   a `settings.json` that Zed created on first launch) into
   `~/.dotfiles-backup/<date-time>/`.
3. Links every package into `$HOME` with `stow --no-folding`: folders
   such as `~/.config/zsh` stay real folders and only the files inside
   are links.
4. Makes zsh the login shell if it is not already.

It is safe to run again: a second run backs up nothing and leaves the
links as they are.

macOS options:

- `--brewfile` (default): the full Homebrew package set
- `--brewfile-small`: the core set only (shell tools, vim, GPG,
  YubiKey, Rectangle, Zed)
- `--no-brewfile`: skip Homebrew packages

### 3. Start zsh

On macOS, open a new terminal window or run `exec zsh -l`. On Debian
and FreeBSD, log out and back in so the new login shell applies.

## After install (optional)

**Touch ID for sudo (macOS 14 or later):**

```zsh
~/.dotfiles/scripts/enable_touchid_sudo.sh --dry-run   # show the file
~/.dotfiles/scripts/enable_touchid_sudo.sh             # write it
```

This writes `/etc/pam.d/sudo_local`, which survives macOS updates.
Inside tmux, sudo still asks for the password.

**SSH and GPG keys:** follow the
[YubiKey guide](https://github.com/drduh/YubiKey-Guide).

**uv on Debian / FreeBSD:** use the
[standalone installer](https://docs.astral.sh/uv/getting-started/installation/).
The shell then generates uv's completions once into
`~/.config/zsh/completions/`. (On macOS, uv comes from the `Brewfile`.)

**If you cloned over HTTPS**, switch the remote to SSH once your keys
are set up:

```sh
git -C ~/.dotfiles remote set-url origin git@github.com:i-am-pierre/dotfiles.git
```

## Daily use

### Update

```sh
git -C ~/.dotfiles pull
~/.dotfiles/install.sh --no-brewfile   # refresh the links
exec zsh                               # or: zr
```

The second line adds links for new files and removes links to deleted
ones. On macOS it also re-applies `scripts/macOS.sh`, which restarts
the Dock and Finder. To apply only the macOS settings:
`bash ~/.dotfiles/scripts/macOS.sh`.

### Python with uv

uv installs Python versions and command-line tools without touching
the system Python:

```zsh
uv python install            # latest Python
uv tool install ruff         # a CLI tool, linked into ~/.local/bin
uv init my-project           # a new project with its own environment
```

`~/.local/bin` is on `PATH` (set in `.zprofile`).

### Homebrew

```zsh
brew bundle --file ~/.dotfiles/Brewfile                               # full set
HOMEBREW_DOTFILES_MINIMAL=1 brew bundle --file ~/.dotfiles/Brewfile   # core set
```

The `Brewfile` lists only the packages I want, not their dependencies
(Homebrew installs those by itself). To add a package, `brew install`
it and add one line to the `Brewfile`. Do not regenerate the file with
`brew bundle dump`, which would list every dependency again.

To remove packages that are not in the `Brewfile`, look at the list
first, and use the same mode (full or core) you installed with:

```zsh
brew bundle cleanup --file ~/.dotfiles/Brewfile           # list only
brew bundle cleanup --file ~/.dotfiles/Brewfile --force   # remove
```

## Where things live

| What | Path |
|---|---|
| Zsh config (`ZDOTDIR`) | `~/.config/zsh/` |
| Zsh history | `~/.local/state/zsh/history` |
| Completion cache | `~/.cache/zsh/zcompdump` |
| Extra completions (this machine only) | `~/.config/zsh/completions/` |
| Git config and global ignore | `~/.config/git/config`, `~/.config/git/ignore` |
| Files moved aside by `install.sh` | `~/.dotfiles-backup/` |

## Troubleshooting

**Completions missing or stale** (for example after installing a new
tool):

```zsh
rm ~/.cache/zsh/zcompdump && exec zsh
```

**Leftovers from older setups**, no longer used:

- `~/.zsh_history`, `~/.zsh_sessions/`: from the macOS default zsh
  setup.
- `~/.config/zsh/.zsh_sessions/`: Terminal.app session files (now
  turned off).
- `~/.config/zsh/.zsh_history`: the old history location. Move it
  instead of deleting it. Close your other zsh windows first, so none
  of them writes to the old file:

  ```zsh
  mkdir -p ~/.local/state/zsh && mv -n ~/.config/zsh/.zsh_history ~/.local/state/zsh/history
  exec zsh
  ```

## Versioning

Releases use calendar versioning, `vYY.MM.N`: the year and month of the
release, then a counter starting at 0 for each month (for example
`v26.12.0`, then `v26.12.1`). Each release is a git tag on `main`.

## License

MIT, see [LICENSE.md](LICENSE.md).
