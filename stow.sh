#!/usr/bin/env bash
# Link selected packages, keeping a timestamped backup of conflicting files.
set -euo pipefail
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# A package contains home-relative dotfiles (for example .bashrc or .config/).
PACKAGES=()
for directory in "$DOTFILES_DIR"/*/; do
    [[ -d "$directory" ]] || continue
    for entry in "$directory".[!.]* "$directory"..?*; do
        [[ -e "$entry" || -L "$entry" ]] || continue
        [[ "${entry##*/}" == .gitignore ]] && continue
        PACKAGES+=("$(basename "$directory")")
        break
    done
done
if [[ ${#PACKAGES[@]} -eq 0 ]]; then
    echo "No Stow packages found in $DOTFILES_DIR" >&2
    exit 1
fi
SIMULATE=false
if [[ "${1:-}" == "--dry-run" ]]; then
    SIMULATE=true
    shift
fi
if [[ $# -eq 0 ]]; then
    set -- "${PACKAGES[@]}"
fi
for package in "$@"; do
    found=false
    for available in "${PACKAGES[@]}"; do
        [[ "$package" == "$available" ]] && found=true
    done
    if ! $found; then
        echo "Unknown package: $package (available: ${PACKAGES[*]})" >&2
        exit 1
    fi
done
if ! command -v stow >/dev/null; then
    echo "Install GNU Stow first: sudo apt-get install stow (Linux) or brew install stow (macOS)." >&2
    exit 1
fi
STOW_ARGS=(--dir="$DOTFILES_DIR" --target="$HOME" --no-folding --verbose)
if $SIMULATE; then
    exec stow "${STOW_ARGS[@]}" --simulate "$@"
fi
# Reject symlinked parent directories before moving anything: they may point
# outside HOME or into another repository.
for package in "$@"; do
    while IFS= read -r -d '' source; do
        relative="${source#"$DOTFILES_DIR/$package/"}"
        parent="$(dirname "$HOME/$relative")"
        while [[ "$parent" != "$HOME" ]]; do
            if [[ -L "$parent" || ( -e "$parent" && ! -d "$parent" ) ]]; then
                echo "Resolve conflicting parent directory first: $parent" >&2
                exit 1
            fi
            parent="$(dirname "$parent")"
        done
    done < <(find "$DOTFILES_DIR/$package" -type f ! -name .gitignore -print0)
done
BACKUP_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-backups/$(date +%Y%m%d-%H%M%S)-$$"
for package in "$@"; do
    while IFS= read -r -d '' source; do
        relative="${source#"$DOTFILES_DIR/$package/"}"
        target="$HOME/$relative"
        # Stow owns relative links into this package; migrate legacy absolute links.
        if [[ -L "$target" && "$target" -ef "$source" && "$(readlink "$target")" != /* ]]; then
            continue
        fi
        if [[ -d "$target" && ! -L "$target" ]]; then
            echo "Expected a file, found a directory: $target" >&2
            exit 1
        fi
        if [[ -e "$target" || -L "$target" ]]; then
            mkdir -p "$BACKUP_DIR/$(dirname "$relative")"
            mv "$target" "$BACKUP_DIR/$relative"
            echo "Backed up: $relative -> $BACKUP_DIR/$relative"
        fi
    done < <(find "$DOTFILES_DIR/$package" -type f ! -name .gitignore -print0)
done
stow "${STOW_ARGS[@]}" --simulate "$@"
stow "${STOW_ARGS[@]}" "$@"
