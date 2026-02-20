# 🌙 Arch Linux Dotfiles

A personal, automated dotfiles configuration tailored for Arch Linux. This setup gracefully handles both **Wayland** and **X11** sessions and provides a fully-featured, beautiful terminal environment out of the box.

## ✨ Features

- **Session Aware**: Automatically detects Wayland vs. X11 and applies the correct configurations (e.g., specific Zellij layouts/clipboard tools).
- **Zsh & Oh My Zsh**: Fully configured with `zsh-autosuggestions`, `zsh-syntax-highlighting`, and the **Powerlevel10k** prompt for a fast, informative shell.
- **Modern Terminal Tools**: Replaces legacy tools with modern rust-based alternatives: `eza` (ls), `bat` (cat), `fd` (find), `ripgrep` (grep).
- **Ghostty & Zellij**: A blazingly fast terminal emulator paired with a highly configured terminal multiplexer.
- **GNOME Configuration**: Backs up and restores the full GNOME desktop configuration (dconf settings) and all installed Shell extensions.
- **Typography**: Includes the beautiful **JetBrains Mono Nerd Font**.
- **Antigravity Setup**: Automatically downloads and configures Antigravity along with custom snippets and settings.
- **Automated Management**: Scripts for both bootstrapping a new installation and backing up configs from an existing system.

## 📦 What's Included

* **Zsh**: Custom aliases (`.zsh_aliases`), environment variables (`.envvars`), and Powerlevel10k theme.
* **Ghostty**: Minimalistic and fast terminal configuration.
* **Zellij**: Workspace layouts and keybindings, plus the `zellij-autolock` plugin.
* **GNOME**: Full dconf dump (`config/gnome/dconf.ini`) and backed-up Shell extensions (`config/gnome/extensions/`).
* **Yazi**: Terminal file manager configuration setup.
* **Antigravity**: User settings and snippets configuration.
* **System Tools**: `btop`, `fzf`, `jq`, `ffmpeg`, `imagemagick`, `yay` (AUR helper) and more.

## 🚀 Installation

> [!WARNING]
> This script is tailored for **Arch Linux** and uses `pacman` and `yay`. Running this on other distributions will not work without modifications.

To bootstrap a new system or apply these dotfiles:

1. Clone the repository:
   ```bash
   git clone https://github.com/guillegil/arch-dotfiles.git ~/Workspace/arch-dotfiles
   cd ~/Workspace/arch-dotfiles
   ```
2. Run the installation script:
   ```bash
   ./install.sh
   ```
   *The script will ask for `sudo` password to install dependencies via `pacman` and install `yay`.*
3. Restart your shell or log out and back in to finalize the change to Zsh.

## 🔄 Updating / Backing Up

If you make changes to your configurations locally (e.g., in `~/.config/`), you can easily back them up into this repository before committing.

Simply run:
```bash
./setup.sh
```
This script will collect your current Zsh, Ghostty, Zellij, and Antigravity configs and copy them back into the repository's directory structure, ready to be pushed to Git.
