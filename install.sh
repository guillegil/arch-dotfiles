#!/bin/bash

# --- 1. Detect Session Type ---
if [[ "$XDG_SESSION_TYPE" == "wayland" || "$WAYLAND_DISPLAY" != "" ]]; then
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
    sudo chsh -s $(which zsh) $USER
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
sudo pacman -S --needed --noconfirm alacritty fzf eza bat zellij btop yazi \
ffmpeg 7zip jq poppler fd ripgrep imagemagick git base-devel unzip $CLIP_PKG

if ! command -v yay &> /dev/null; then
    echo " Yogurt: Installing yay (AUR helper)..."
    git clone https://aur.archlinux.org/yay.git /tmp/yay
    cd /tmp/yay && makepkg -si --noconfirm && cd -
fi

echo "📦 Installing AUR tools..."
yay -S --noconfirm ripdrag

# --- 5. Create Config Directories ---
echo "📂 Creating configuration directory structure..."
mkdir -p ~/.config/alacritty/themes
mkdir -p ~/.config/zellij/plugins
mkdir -p ~/.config/yazi
mkdir -p ~/.oh-my-zsh/custom/plugins
mkdir -p ~/.oh-my-zsh/custom/themes

# --- 6. Download External Files (Plugins) ---
echo "🔌 Downloading Zsh plugins..."
# Oh My Zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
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

# Alacritty Themes
echo "🎨 Downloading Alacritty Catppuccin theme..."
curl -L "https://raw.githubusercontent.com/catppuccin/alacritty/main/catppuccin-mocha.toml" \
    -o ~/.config/alacritty/themes/catppuccin-mocha.toml

# --- 7. Copy Config Files (Session Aware) ---
echo "📋 Copying configuration files for $SESSION..."

# These assume you have a 'configs' folder in your current directory
# Copy shared configs
cp ./zsh/.envvars ~/.envvars
co ./zsh/.zsh_aliases ~/.zsh_aliases
cp ./zsh/.zshrc ~/.zshrc
cp ./alacritty/alacritty.toml ~/.config/alacritty/alacritty.toml

# Copy Session-Specific configs
if [ "$SESSION" == "wayland" ]; then
    # Look for files with .wayland extension
    [[ -f "./zellij/config.wayland.kdl" ]] && cp ./zellij/config.wayland.kdl ~/.config/zellij/config.kdl
else
    # Look for files with .x11 extension
    [[ -f "./zellij/config.x11.kdl" ]] && cp ./zellij/config.x11.kdl ~/.config/zellij/config.kdl
fi

echo "✨ Installation complete! Please log out and back in to finalize the shell change."
