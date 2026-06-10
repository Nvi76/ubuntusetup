#!/usr/bin/env bash

# UI helpers
RED='\033[0;31m'; GREEN="\e[38;2;85;207;62m"; YELLOW='\033[1;33m'; NC='\033[0m'
info()  { echo -e "${YELLOW}=> $1${NC}"; }
ok()    { echo -e "${GREEN}=> $1${NC}"; }
err()   { echo -e "${RED}=> $1${NC}"; }
header(){ echo; echo -e "${GREEN}══ $1 ══${NC}"; }

# == Security ==
        clear
        header "Security"
        # Update ClamAV & Rkhunter
        sudo systemctl stop clamav-freshclam || exit 1
        sudo freshclam || exit 1
        sudo rkhunter --update || exit 1
        sudo systemctl start clamav-freshclam || exit 1

        # Update Hblock
        hblock || exit 1

        # Update system
        sudo nala full-upgrade -y || exit 1

# == AI tools ==
        clear
        header "AI Tools"
        
        if command -v ollama >/dev/null 2>&1; then
        # Update Ollama
            info "Checking for Ollama updates..."
            current_ollama=$(ollama -v 2>/dev/null | awk '{print $NF}' | sed 's/^v//')
            latest_ollama=$(curl -sL https://api.github.com/repos/ollama/ollama/releases/latest | grep -oP '"tag_name": "v\K[^"]*')

            if [ -n "$latest_ollama" ] && [ "$current_ollama" != "$latest_ollama" ]; then
                info "New Ollama version found: $latest_ollama (Current: $current_ollama). Updating..."
                curl -fsSL https://ollama.com/install.sh | sh
            else
                info "Ollama is up to date ($current_ollama)."
            fi
        fi

        if command -v opencode >/dev/null 2>&1; then
            # Update OpenCode
            info "Checking for OpenCode updates..."
            export PATH="$PATH:$HOME/.opencode/bin"
            current_opencode=$(opencode --version 2>/dev/null | awk '{print $NF}')
            latest_opencode=$(curl -sL https://opencode.ai/install | grep -m 1 "VERSION=" | cut -d'"' -f2)

            if [ -n "$latest_opencode" ] && [ "$current_opencode" != "$latest_opencode" ]; then
                info "New OpenCode version found: $latest_opencode (Current: $current_opencode). Updating..."
                curl -fsSL https://opencode.ai/install | bash
            else
                info "OpenCode is up to date ($current_opencode)."
            fi

        fi

# == Apps ==
        clear
        header "Apps"
        # Update Flatpak apps
        flatpak update -y || exit 1

        # Update Atuin
        if command -v atuin &>/dev/null; then
            atuin update
        fi

        # Update Homebrew
        if command -v brew &>/dev/null; then
            brew update || exit 1
            brew upgrade || exit 1
        fi

        # Update Nixpkgs
        if command -v nix &>/dev/null; then
            nix-channel --update || exit 1
            nix profile upgrade --all || exit 1
        else
            info "Skipping, Nix is not installed or not in the PATH"
        fi

# == Shell Tools ==
        clear
        header "Shell Tools"
        # Update ble.sh (git install)
        if [ -d "$HOME/.local/share/blesh" ] && [ ! -f "$HOME/.local/share/blesh/.git" ]; then
            if command -v nix &>/dev/null && nix profile list 2>/dev/null | grep -q ble-sh; then
                info "Updating ble.sh via nix..."
                nix profile upgrade ble-sh 2>/dev/null || true
            fi
        fi

        if [ -d "$HOME/.local/share/blesh/.git" ]; then
            info "Updating ble.sh..."
            git -C "$HOME/.local/share/blesh" pull --recurse-submodules
            make -C "$HOME/.local/share/blesh" install PREFIX="$HOME/.local"
        fi

        # Update Oh My Zsh
        if [ -d "$HOME/.oh-my-zsh/.git" ]; then
            info "Updating Oh My Zsh..."
            git -C "$HOME/.oh-my-zsh" pull --ff-only
        fi

        # Update zsh plugins
        ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
        if [ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions/.git" ]; then
            info "Updating zsh-autosuggestions..."
            git -C "$ZSH_CUSTOM/plugins/zsh-autosuggestions" pull --ff-only
        fi
        if [ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting/.git" ]; then
            info "Updating zsh-syntax-highlighting..."
            git -C "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" pull --ff-only
        fi

# == Power Management ==
        clear
        header "Power Management"
        # Update auto-cpufreq
        if command -v auto-cpufreq &>/dev/null; then
            info "Updating auto-cpufreq..."
            sudo auto-cpufreq --update || info "auto-cpufreq update skipped"
        fi

ok "All Updates Complete"
