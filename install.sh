#!/bin/bash

# Simple dotfiles install script

set -e

# Check if stow is installed
if ! command -v stow >/dev/null 2>&1; then
    echo "Error: stow is required but not installed."
    echo "Install it with: brew install stow (macOS) or sudo apt install stow (Linux)"
    exit 1
fi

# Install all dotfiles
echo "Installing dotfiles..."

packages=("git" "zsh" "nvim" "vim" "bash" "tmux" "starship" "zed" "wezterm")

for package in "${packages[@]}"; do
    echo "Installing $package"
    stow "$package"
done


DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Linking agent instructions..."
agents_src="$DOTFILES_DIR/agents/AGENTS_MD_TEMPLATE.md"
mkdir -p "$HOME/.claude" "$HOME/.codex"
ln -sfn "$agents_src" "$HOME/.claude/CLAUDE.md"
ln -sfn "$agents_src" "$HOME/.codex/AGENTS.md"

# Sync Zed config to Windows (WSL only)
# On WSL, Zed runs as a native Windows app and reads its config from the Windows
# AppData dir, which stow cannot symlink into. So we copy the files explicitly.
if command -v cmd.exe >/dev/null 2>&1; then
    echo "Syncing Zed config to Windows..."
    zed_src="$DOTFILES_DIR/zed/.config/zed"
    zed_files=(keymap.json)
    win_user=$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')
    win_dst="/mnt/c/Users/$win_user/AppData/Roaming/Zed"
    if [ -d "$win_dst" ]; then
        for f in "${zed_files[@]}"; do
            cp "$zed_src/$f" "$win_dst/$f"
        done
        echo "  Synced to $win_dst"
    else
        echo "  Windows Zed config dir not found: $win_dst (skipped)"
    fi
fi

echo "Done! Dotfiles installed successfully."
