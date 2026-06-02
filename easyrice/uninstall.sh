#!/usr/bin/env bash
# Purpose: Clean uninstaller script for EasyRice.
# Reverts symlinks and restores backups created by install.sh.

set -euo pipefail

# Output coloring helpers
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}ℹ [INFO]${NC} $1"; }
log_ok() { echo -e "${GREEN}✨ [OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}⚠️ [WARN]${NC} $1"; }

# Purpose: Safely delete symlink and restore backup
revert_symlink() {
    local target_path="$1"
    
    if [ -L "$target_path" ]; then
        log_info "Removing symlink: $target_path"
        rm "$target_path"
        
        # Restore backup if it exists
        if [ -f "${target_path}.bak" ] || [ -d "${target_path}.bak" ]; then
            log_ok "Restoring backup for: $target_path"
            mv "${target_path}.bak" "$target_path"
        fi
    elif [ -f "$target_path" ] || [ -d "$target_path" ]; then
        log_warn "Configuration at $target_path is not a symlink, skipping..."
    fi
}

log_info "Starting EasyRice cleanup..."

# 1. Revert quickshell shell symlink
revert_symlink "$HOME/.config/quickshell/easyrice"

# 2. Revert Hyprland configuration symlink
revert_symlink "$HOME/.config/hypr/hyprland.conf"

# 3. Revert Foot terminal config symlink
revert_symlink "$HOME/.config/foot/foot.ini"

# 4. Revert Starship config symlink
revert_symlink "$HOME/.config/starship.toml"

# 5. Remove easyrice data files
if [ -d "$HOME/.config/easyrice" ]; then
    log_info "Removing EasyRice configuration data directory: ~/.config/easyrice"
    rm -rf "$HOME/.config/easyrice"
fi

# 6. Clean compiled QML plugin binaries inside local folder
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if [ -d "$SCRIPT_DIR/plugin/build" ]; then
    log_info "Cleaning CMake build cache..."
    rm -rf "$SCRIPT_DIR/plugin/build"
fi
if [ -d "$SCRIPT_DIR/shell/EasyRiceHelper" ]; then
    log_info "Removing compiled C++ QML plugin files..."
    rm -rf "$SCRIPT_DIR/shell/EasyRiceHelper"
fi

log_ok "EasyRice has been cleanly uninstalled from your user environment!"
