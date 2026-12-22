install_stow() {
    command -v stow &>/dev/null && return
    step "Installing GNU Stow..."
    if [[ "$OS" == "Darwin" ]] || $NO_SUDO; then
        brew install stow
    else
        sudo apt-get install -y stow
    fi
}

sync_dotfiles() {
    step "Syncing dotfiles with GNU Stow..."
    "$DOTFILES_DIR/stow.sh" "$@"
}
