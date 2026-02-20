#!/bin/bash
set -euo pipefail

# Change to the directory where this script lives so relative paths always work
cd "$(dirname "$0")"

# --- 1. Detect Session Type ---
if [[ "${XDG_SESSION_TYPE:-}" == "wayland" || "${WAYLAND_DISPLAY:-}" != "" ]]; then
    SESSION="wayland"
    CLIP_PKG="wl-clipboard"
    echo "🌐 Environment: Wayland detected."
else
    SESSION="x11"
    CLIP_PKG="xclip"
    echo "🖥️ Environment: X11 detected."
fi

# --- 2. Shell Management ---
if [[ "$SHELL" != */zsh ]]; then
    echo "🐚 Zsh is not your default shell. Installing and setting it up..."
    sudo pacman -S --needed --noconfirm zsh zsh-completions
    sudo chsh -s "$(command -v zsh)" "$USER"
else
    echo "🐚 Zsh is already the default shell."
fi

# --- 3. Font Installation (JetBrains Mono Nerd Font) ---
FONT_DIR="${HOME}/.local/share/fonts"
mkdir -p "$FONT_DIR"
if ! fc-list | grep -qi "JetBrainsMono"; then
    echo "🔤 Downloading JetBrainsMono Nerd Font v3.4.0..."
    FONT_ZIP="/tmp/JetBrainsMono.zip"
    curl -L "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/JetBrainsMono.zip" -o "$FONT_ZIP"

    echo "📦 Decompressing fonts..."
    unzip -o "$FONT_ZIP" -d "$FONT_DIR"

    echo "🔄 Reloading font cache..."
    fc-cache -fv
    rm "$FONT_ZIP"
else
    echo "🔤 JetBrainsMono Nerd Font already installed."
fi

# --- 4. Dependencies & AUR Helper ---
echo "📦 Installing core dependencies..."
sudo pacman -S --needed --noconfirm ghostty fzf eza bat zellij btop yazi \
    ffmpeg 7zip jq poppler fd ripgrep imagemagick git base-devel unzip "$CLIP_PKG"

if ! command -v yay &>/dev/null; then
    echo "📦 Installing yay (AUR helper)..."
    # Use a subshell so failures don't strand us in /tmp/yay
    (git clone https://aur.archlinux.org/yay.git /tmp/yay && cd /tmp/yay && makepkg -si --noconfirm)
fi

echo "📦 Installing AUR tools..."
yay -S --noconfirm ripdrag

# --- 5. Create Config Directories ---
echo "📂 Creating configuration directory structure..."
mkdir -p ~/.config/ghostty
mkdir -p ~/.config/zellij/plugins
mkdir -p ~/.config/yazi
mkdir -p ~/.config/Antigravity/User/snippets
mkdir -p ~/.local/share/applications
mkdir -p ~/.local/bin
mkdir -p ~/.oh-my-zsh/custom/plugins
mkdir -p ~/.oh-my-zsh/custom/themes

# --- 6. Download External Files (Plugins) ---
echo "🔌 Downloading Zsh plugins..."

# Oh My Zsh
if [ ! -d "${HOME}/.oh-my-zsh" ]; then
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# Zsh Plugins
[[ ! -d ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions ]] && \
    git clone https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
[[ ! -d ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting ]] && \
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
[[ ! -d ~/.oh-my-zsh/custom/themes/powerlevel10k ]] && \
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.oh-my-zsh/custom/themes/powerlevel10k

# Zellij Plugins
echo "🔌 Downloading Zellij Autolock..."
curl -L "https://github.com/fresh2dev/zellij-autolock/releases/latest/download/zellij-autolock.wasm" \
    -o ~/.config/zellij/plugins/zellij-autolock.wasm

# --- 7. Install Antigravity ---
ANTIGRAVITY_URL="https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/1.18.3-4739469533380608/linux-x64/Antigravity.tar.gz"
ANTIGRAVITY_DIR="${HOME}/.local/lib/antigravity"

if [ ! -f "${ANTIGRAVITY_DIR}/antigravity" ]; then
    echo "📥 Downloading Antigravity..."
    ANTIGRAVITY_TGZ="/tmp/Antigravity.tar.gz"
    curl -L "$ANTIGRAVITY_URL" -o "$ANTIGRAVITY_TGZ"
    mkdir -p "$ANTIGRAVITY_DIR"
    tar -xzf "$ANTIGRAVITY_TGZ" -C "$ANTIGRAVITY_DIR" --strip-components=1
    rm "$ANTIGRAVITY_TGZ"

    ln -sf "${ANTIGRAVITY_DIR}/antigravity" "${HOME}/.local/bin/antigravity"
    echo "✅ Antigravity installed to ${ANTIGRAVITY_DIR}"
else
    echo "✅ Antigravity is already installed."
fi

# Install desktop entry
if [ -f "./.local/share/applications/antigravity.desktop" ]; then
    cp ./.local/share/applications/antigravity.desktop ~/.local/share/applications/
    update-desktop-database ~/.local/share/applications/ 2>/dev/null || true
    echo "✅ Antigravity desktop entry installed."
fi

# --- 8. Copy Config Files (Session Aware) ---
echo "📋 Copying configuration files for $SESSION..."

# Copy shared configs
[ -f "./zsh/.envvars" ]     && cp ./zsh/.envvars ~/.envvars
[ -f "./zsh/.zsh_aliases" ] && cp ./zsh/.zsh_aliases ~/.zsh_aliases
[ -f "./zsh/.zshrc" ]       && cp ./zsh/.zshrc ~/.zshrc
[ -f "./zsh/.p10k.zsh" ]    && cp ./zsh/.p10k.zsh ~/.p10k.zsh
[ -f "./config/ghostty/config" ] && cp ./config/ghostty/config ~/.config/ghostty/config

# Antigravity config
ANTIGRAVITY_CONF="${HOME}/.config/Antigravity/User"
if [ -f "./config/antigravity/settings.json" ]; then
    cp ./config/antigravity/settings.json "${ANTIGRAVITY_CONF}/settings.json"
    echo "✅ Antigravity settings.json restored."
fi
if [ -d "./config/antigravity/snippets" ]; then
    cp -r ./config/antigravity/snippets/. "${ANTIGRAVITY_CONF}/snippets/"
    echo "✅ Antigravity snippets restored."
fi

# Copy Session-Specific configs
if [ "$SESSION" == "wayland" ]; then
    [[ -f "./config/zellij/config.wayland.kdl" ]] && cp ./config/zellij/config.wayland.kdl ~/.config/zellij/config.kdl
else
    [[ -f "./config/zellij/config.x11.kdl" ]] && cp ./config/zellij/config.x11.kdl ~/.config/zellij/config.kdl
fi

echo "✨ Installation complete! Please log out and back in to finalize the shell change."
