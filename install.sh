#!/usr/bin/env bas#!/usr/bin/env bash

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-}"

if [[ -z "$TARGET" ]]; then
    echo "Usage: $0 [desktop|server]"
    exit 1
fi

if [[ "$TARGET" != "desktop" && "$TARGET" != "server" ]]; then
    echo "Invalid target: $TARGET"
    echo "Usage: $0 [desktop|server]"
    exit 1
fi


install_packages() {
    local packages=("$@")
    local missing=()

    for pkg in "${packages[@]}"; do
        if ! dpkg -s "$pkg" &>/dev/null; then
            missing+=("$pkg")
        fi
    done

    if [[ ${#missing[@]} -eq 0 ]]; then
        echo "All required packages already installed."
        return
    fi

    echo "Installing missing packages:"
    printf '  %s\n' "${missing[@]}"

    sudo apt install -y --no-install-recommends "${missing[@]}"
}


link() {
    local src="$1"
    local dest="$2"

    mkdir -p "$(dirname "$dest")"

    if [[ -e "$dest" || -L "$dest" ]]; then
        rm -rf "$dest"
    fi

    ln -s "$src" "$dest"

    echo "linked: $dest -> $src"
}


echo "Checking dependencies..."

# Packages shared by every machine
install_packages \
    git \
    neovim \
    tmux \
    curl \
    ripgrep \
    fd-find \
    fzf


if [[ "$TARGET" == "desktop" ]]; then

    echo "Installing desktop packages..."

    install_packages \
        alacritty \
        waybar

fi


if [[ "$TARGET" == "server" ]]; then

    echo "Installing server packages..."

    install_packages \
        openssh-client \
        htop \
        unzip

fi


echo "Installing shared configs..."

# Neovim
link "$DOTFILES/nvim" "$HOME/.config/nvim"

# tmux
link "$DOTFILES/tmux/tmux.conf" "$HOME/.tmux.conf"

# zsh + starship prompt
link "$DOTFILES/zsh/zshrc" "$HOME/.zshrc"
link "$DOTFILES/zsh/starship.toml" "$HOME/.config/starship.toml"


# Uncomment when ready
# link "$DOTFILES/bash/bashrc" "$HOME/.bashrc"
# link "$DOTFILES/git/gitconfig" "$HOME/.gitconfig"


echo "Installing TPM..."

if [[ ! -d "$HOME/.tmux/plugins/tpm" ]]; then
    git clone \
        https://github.com/tmux-plugins/tpm \
        "$HOME/.tmux/plugins/tpm"
else
    echo "TPM already installed."
fi


if [[ "$TARGET" == "desktop" ]]; then

    echo "Installing desktop configs..."

    link "$DOTFILES/desktop/hypr" \
        "$HOME/.config/hypr"

    link "$DOTFILES/desktop/waybar" \
        "$HOME/.config/waybar"

    link "$DOTFILES/desktop/alacritty" \
        "$HOME/.config/alacritty"

fi


# if [[ "$TARGET" == "server" ]]; then
#
#     echo "Installing server configs..."
#
#     if [[ -f "$DOTFILES/server/ssh/config" ]]; then
#         mkdir -p "$HOME/.ssh"
#
#         link "$DOTFILES/server/ssh/config" \
#             "$HOME/.ssh/config"
#
#         chmod 600 "$HOME/.ssh/config"
#     fi
#
# fi


echo
echo "Installation complete."
