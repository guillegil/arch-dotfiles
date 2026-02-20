#!/bin/bash
set -euo pipefail

# Change to the directory where this script lives so relative paths always work
cd "$(dirname "$0")"

# --- 1. Setup Directory Structure ---
echo "📂 Preparing dotfiles directory..."
mkdir -p ./zsh ./config/zellij ./config/ghostty ./config/antigravity/snippets ./config/gnome/extensions ./.local/share/applications

# --- 2. Detect Session Type ---
# We detect this to know which suffix to give the Zellij config
if [[ "${XDG_SESSION_TYPE:-}" == "wayland" || "${WAYLAND_DISPLAY:-}" != "" ]]; then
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
    echo "✅ .envvars backed up."
else
    echo "⚠️ .envvars not found in home directory."
fi

if [ -f ~/.zsh_aliases ]; then
    cp ~/.zsh_aliases ./zsh/.zsh_aliases
    echo "✅ .zsh_aliases backed up."
else
    echo "⚠️ .zsh_aliases not found in home directory."
fi

# Backup .zshrc
if [ -f ~/.zshrc ]; then
    cp ~/.zshrc ./zsh/.zshrc
    echo "✅ .zshrc backed up."
else
    echo "⚠️ .zshrc not found in home directory."
fi

# Backup .p10k.zsh
if [ -f ~/.p10k.zsh ]; then
    cp ~/.p10k.zsh ./zsh/.p10k.zsh
    echo "✅ .p10k.zsh backed up."
else
    echo "⚠️ .p10k.zsh not found in home directory."
fi

# --- 4. Backup Session-Specific Configs ---
echo "📋 Backing up session-specific Zellij configuration..."

if [ -f ~/.config/zellij/config.kdl ]; then
    # We save it with the extension expected by the install script
    cp ~/.config/zellij/config.kdl "./config/zellij/config.${SESSION}.kdl"
    echo "✅ Zellij config saved as config.${SESSION}.kdl"
else
    echo "⚠️ Zellij config not found."
fi

# Backup Ghostty config
echo "📋 Backing up Ghostty configuration..."
if [ -f ~/.config/ghostty/config ]; then
    cp ~/.config/ghostty/config ./config/ghostty/config
    echo "✅ Ghostty config backed up."
else
    echo "⚠️ Ghostty config not found."
fi

# Backup Antigravity config
echo "📋 Backing up Antigravity configuration..."
ANTIGRAVITY_CONF="${HOME}/.config/Antigravity/User"
if [ -f "${ANTIGRAVITY_CONF}/settings.json" ]; then
    cp "${ANTIGRAVITY_CONF}/settings.json" ./config/antigravity/settings.json
    echo "✅ Antigravity settings.json backed up."
else
    echo "⚠️ Antigravity settings.json not found."
fi

if [ -d "${ANTIGRAVITY_CONF}/snippets" ]; then
    cp -r "${ANTIGRAVITY_CONF}/snippets/." ./config/antigravity/snippets/
    echo "✅ Antigravity snippets backed up."
else
    echo "⚠️ Antigravity snippets directory not found."
fi

# Backup Antigravity desktop entry
echo "📋 Backing up Antigravity desktop entry..."
ANTIGRAVITY_DESKTOP=$(find "${HOME}/.local/share/applications" -iname '*antigravity*.desktop' 2>/dev/null | head -n 1)
if [ -n "${ANTIGRAVITY_DESKTOP:-}" ]; then
    cp "$ANTIGRAVITY_DESKTOP" ./.local/share/applications/
    echo "✅ Antigravity desktop entry backed up: $(basename "$ANTIGRAVITY_DESKTOP")"
else
    echo "⚠️ Antigravity desktop entry not found in ~/.local/share/applications."
fi

# --- 5. Backup GNOME Configuration ---
if [[ "${XDG_CURRENT_DESKTOP:-}" == *"GNOME"* ]] || command -v gnome-shell &>/dev/null; then
    echo "📋 Backing up GNOME configuration..."

    # Backup dconf settings
    if command -v dconf &>/dev/null; then
        dconf dump /org/gnome/ > ./config/gnome/dconf.ini
        echo "✅ GNOME dconf settings backed up to config/gnome/dconf.ini"
    else
        echo "⚠️ dconf not found, skipping GNOME settings dump."
    fi

    # Backup installed GNOME Shell extensions
    EXTENSIONS_SRC="${HOME}/.local/share/gnome-shell/extensions"
    if [ -d "$EXTENSIONS_SRC" ] && [ -n "$(ls -A "$EXTENSIONS_SRC" 2>/dev/null)" ]; then
        rm -rf ./config/gnome/extensions/*
        cp -r "${EXTENSIONS_SRC}/." ./config/gnome/extensions/
        echo "✅ GNOME extensions backed up ($(ls ./config/gnome/extensions | wc -l) extensions)."
    else
        echo "⚠️ No GNOME extensions found in ${EXTENSIONS_SRC}."
    fi
else
    echo "ℹ️  GNOME not detected, skipping GNOME backup."
fi

# --- 6. Summary ---
echo "------------------------------------------"
echo "✨ Backup complete!"
echo "Files are now organized in the current directory."
echo "You can now commit these to your git repository."
