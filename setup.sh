#!/bin/bash

# --- 1. Setup Directory Structure ---
echo "📂 Preparing dotfiles directory..."
mkdir -p ./zsh ./alacritty ./zellij

# --- 2. Detect Session Type ---
# We detect this to know which suffix to give the Zellij config
if [[ "$XDG_SESSION_TYPE" == "wayland" || "$WAYLAND_DISPLAY" != "" ]]; then
    SESSION="wayland"
else
    SESSION="x11"
fi

echo "🖥️ Current session: $SESSION. Saving configs..."

# --- 3. Backup Shared Configs ---
echo "📋 Backing up shared configurations..."

# Backup .envvars
if [ -f ~/.envvars ]; then
    cp ~/.envvars ./zsh/.envvars
    echo ".envvars backed up."
else
    echo ".envvars not found in home directory."
fi

if [ -f ~/.zsh_aliases ]; then
   cp ~/.zsh_aliases ./zsh/.zsh_aliases
   echo ".zsh_aliases backed up."
else
   echo ".zsh_aliases not found in home directory"
fi

# Backup .zshrc
if [ -f ~/.zshrc ]; then
    cp ~/.zshrc ./zsh/.zshrc
    echo "✅ .zshrc backed up."
else
    echo "⚠️ .zshrc not found in home directory."
fi

# Backup Alacritty config
if [ -f ~/.config/alacritty/alacritty.toml ]; then
    cp ~/.config/alacritty/alacritty.toml ./alacritty/alacritty.toml
    echo "✅ alacritty.toml backed up."
else
    echo "⚠️ Alacritty config not found."
fi

# --- 4. Backup Session-Specific Configs ---
echo "📋 Backing up session-specific Zellij configuration..."

if [ -f ~/.config/zellij/config.kdl ]; then
    # We save it with the extension expected by the setup script
    cp ~/.config/zellij/config.kdl "./zellij/config.${SESSION}.kdl"
    echo "✅ Zellij config saved as config.${SESSION}.kdl"
else
    echo "⚠️ Zellij config not found."
fi

# --- 5. Summary ---
echo "------------------------------------------"
echo "✨ Backup complete!"
echo "Files are now organized in the current directory."
echo "You can now commit these to your git repository."
