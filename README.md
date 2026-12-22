# dotfiles

Personal setup scripts for macOS and Debian/Ubuntu (including WSL). Installs
fish, starship, fonts, git/SSH config, and syncs fish config via GNU Stow.

## Quick start

On a fresh machine, `curl` may not be installed yet. Install it first, then
fetch and run the bootstrap script:

```sh
command -v curl >/dev/null || (sudo apt-get update -q && sudo apt-get install -y curl)
curl -fsSL https://raw.githubusercontent.com/kjellbergalbin/dotfiles/main/bootstrap.sh | bash
```

(macOS ships with `curl` preinstalled, so the first line is a no-op there.)

This clones the repo into `~/Repositories/dotfiles` (pulling latest if it's
already there) and runs `install.sh`.

Already have the repo cloned? Just run:

```sh
./install.sh
```

Both scripts are safe to re-run.

### Fish-only install

Want just the fish shell setup (e.g. a new user account on an existing
machine) without SSH key generation or the private-repo hook? Pass
`--fish-only`:

```sh
./install.sh --fish-only
# or, from scratch:
curl -fsSL https://raw.githubusercontent.com/kjellbergalbin/dotfiles/main/bootstrap.sh | bash -s -- --fish-only
```

This still installs base packages, fish, starship, and the Nerd Font
(respecting headless/server mode), and syncs the fish config — it just skips
SSH key/agent setup, the WSL git credential manager step, and the
dotfiles-private hook.

### No-sudo install

For an extra/restricted Linux account with no sudo access (assumes an admin
already installed base packages like `curl`/`git`), add `--no-sudo`:

```sh
./install.sh --fish-only --no-sudo
```

This skips `apt`/system-package steps entirely. Instead it installs a
user-owned Homebrew into `~/.homebrew` (no root required) and uses it to
install fish and starship. For the default shell, it tries `chsh` (works if
your account has a password set); if that's not possible without root, it
falls back to appending an auto-exec-fish snippet to `~/.bashrc` (or
`~/.profile`) so fish starts automatically on login instead.

## What it sets up

- **Homebrew** (macOS) or base build tools via `apt` (Linux)
- **fish** as the default shell
- **starship** prompt
- **JetBrains Mono Nerd Font** (skipped in headless/server mode or WSL, where
  it's installed on the Windows host instead)
- **SSH key + config**: generates `~/.ssh/id_ed25519` if missing, adds it to
  the macOS Keychain or a Linux ssh-agent, and prints the public key at the
  end to add to GitHub/GitLab
- **fish config sync**: symlinks `fish/config.fish`, `fish/conf.d/*`, and
  `fish/functions/*` from this repo into `~/.config/fish/`

Detects WSL and headless Linux (no `DISPLAY`/`WAYLAND_DISPLAY`) and adjusts
steps accordingly (e.g. skips fonts, sets up Git Credential Manager on WSL).

## Managing dotfiles with GNU Stow

Following [Jake Wiesler's guide](https://www.jakewiesler.com/blog/managing-dotfiles),
each package mirrors paths relative to your home directory. This repository stays
in `~/Repositories/dotfiles`; always pass `--target="$HOME"` when using Stow directly.

```text
fish/.config/fish/        Fish config, aliases, functions, plugin list
bash/.bashrc             Bash interactive configuration
bash/.bash_logout        Bash logout configuration
bash/.profile            Login shell configuration
git/.gitconfig           Git identity/configuration
nvim/.config/nvim/       Neovim config and plugin lock file
wezterm/.config/wezterm/  WezTerm config
modules/                 Dependency and machine setup functions
bootstrap.sh             Clone/update this repository and run install.sh
install.sh               Install tools and link all packages (--fish-only for Fish)
stow.sh                  Link selected packages, backing up conflicts first
```

Install Stow with `sudo apt-get install stow` on Debian/Ubuntu or `brew install stow`
on macOS. From this repository:

```sh
./stow.sh --dry-run          # Preview all packages; existing files report conflicts
./stow.sh                    # Back up conflicting files, then link all packages
./stow.sh fish nvim          # Or select packages for this machine
```

Conflicting files and symlinks are moved to a timestamped directory under
`${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-backups/`. Review the backup path
printed by the script. It does not merge local files into the repository.
Inspect and copy any changes you want to keep before linking on another machine.
The script refuses symlinked parent directories; resolve these explicitly first.

For direct use on a machine without conflicting files:

```sh
stow --dir="$PWD" --target="$HOME" --no-folding fish bash git nvim wezterm
# Remove managed links, keeping repository files:
stow --dir="$PWD" --target="$HOME" --delete fish bash git nvim wezterm
```

`--no-folding` keeps shared directories such as `~/.config` as real directories.
Editing a linked file updates the copy in this repo. Review and save changes with:

```sh
git diff
git add fish bash git nvim wezterm README.md stow.sh modules install.sh .gitignore
git commit -m "Manage dotfiles with GNU Stow"
git push
```

To restore a backup, first remove the corresponding Stow links using `--delete`,
then move backed-up files to their original paths under your home directory.

`install.sh` installs its existing tools and links all five packages: Fish, Bash,
Git, Neovim, and WezTerm. Use `--fish-only` to link just Fish, or `./stow.sh`
to link selected packages without running machine setup. Neovim and WezTerm
must be installed separately. Fish's generated
`fish_variables`, installed plugin code, histories, credentials, SSH keys, and
application caches stay outside Git. The Fish plugin list is saved; install
[Fisher](https://github.com/jorgebucaran/fisher) and run `fisher update` in Fish
on a new machine to restore its plugins. SSH agent configuration is still generated
by `install.sh`, rather than stored in a package. Neovim uses `vim.pack` and needs
a compatible Neovim version; WezTerm currently assumes Linux paths and fonts.

## Private companion repo

Anything sensitive (credential rotation scripts, internal config) lives in a
separate private repo, [dotfiles-private](https://github.com/kjellbergalbin/dotfiles-private),
kept out of this public repo on purpose. If cloned at
`~/Repositories/dotfiles-private`, `install.sh` will detect it and surface any
available follow-up steps (e.g. rotating a Claude Code API key). On a brand
new machine, `install.sh` prints the clone command to run once your new SSH
key has been added to GitHub.

## Adding packages

Create a directory named for the application and mirror its path under your home
inside it. For Herdr, use `herdr/.config/herdr/config.toml`, which links to
`~/.config/herdr/config.toml`. Run `./stow.sh herdr` to back up the existing file
and link the package. The helper discovers packages containing dotfiles
automatically, so new packages also participate in the default install.

This checkout lives at `~/dotfiles`. Use `--target="$HOME"` with direct Stow
commands so the destination is explicit regardless of where the repo is cloned.
