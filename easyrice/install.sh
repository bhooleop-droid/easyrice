#!/usr/bin/env bash
# Purpose: Universal installer script for EasyRice desktop shell.
# Distro-agnostic, backup-safe, idempotent, with dry-run support.

set -euo pipefail

# Output coloring helpers
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}ℹ [INFO]${NC} $1"; }
log_ok() { echo -e "${GREEN}✨ [OK]${NC} $1"; }
log_warn() { echo -e "${YELLOW}⚠️ [WARN]${NC} $1"; }
log_error() { echo -e "${RED}❌ [ERROR]${NC} $1"; }

DRY_RUN=false
VERBOSE=false

# Purpose: Print help instructions
show_help() {
    echo "Usage: ./install.sh [options]"
    echo "Options:"
    echo "  -h, --help      Show this help message and exit"
    echo "  -d, --dry-run   Show commands that would be run without executing them"
    echo "  -v, --verbose   Show verbose build output"
    exit 0
}

# Parse options
for arg in "$@"; do
    case $arg in
        -h|--help) show_help ;;
        -d|--dry-run) DRY_RUN=true ;;
        -v|--verbose) VERBOSE=true ;;
    esac
done

if [ "$DRY_RUN" = true ]; then
    log_info "Running in DRY-RUN mode. No changes will be written."
fi

# Purpose: Auto-detect host Linux distribution
detect_distro() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        echo "${ID:-unknown}"
    else
        echo "unknown"
    fi
}

DISTRO=$(detect_distro)
log_info "Detected distribution: $DISTRO"

# Purpose: Install system dependencies per distro
install_deps() {
    log_info "Installing dependencies..."
    
    # Packages mapping
    case "$DISTRO" in
        arch|artix)
            DEPS="hyprland foot starship fish qt6-base qt6-declarative qt6-multimedia python python-pillow cmake ninja gcc"
            log_info "Distro package manager: pacman"
            if [ "$DRY_RUN" = true ]; then
                echo "sudo pacman -S --needed --noconfirm $DEPS"
            else
                sudo pacman -S --needed --noconfirm $DEPS
            fi
            ;;
        fedora)
            DEPS="hyprland foot starship fish qt6-qtbase-devel qt6-qtdeclarative-devel qt6-qtmultimedia-devel python3 python3-pillow cmake ninja-build gcc-c++"
            log_info "Distro package manager: dnf"
            if [ "$DRY_RUN" = true ]; then
                echo "sudo dnf install -y $DEPS"
            else
                sudo dnf install -y $DEPS
            fi
            ;;
        debian|ubuntu|pop|mint)
            DEPS="foot fish qt6-base-dev qt6-declarative-dev qt6-multimedia-dev python3 python3-pillow cmake ninja-build g++"
            log_info "Distro package manager: apt-get"
            log_warn "Hyprland and Quickshell packages may need custom repositories on older Debian releases."
            if [ "$DRY_RUN" = true ]; then
                echo "sudo apt-get update && sudo apt-get install -y $DEPS"
            else
                sudo apt-get update
                sudo apt-get install -y $DEPS
            fi
            ;;
        nixos)
            log_warn "NixOS detected. Ensure packages (hyprland, quickshell, foot, python3Packages.pillow, cmake, ninja) are listed in your configuration.nix or home.nix."
            ;;
        *)
            log_warn "Unknown distribution '$DISTRO'. Proceeding with manual dependency validation..."
            ;;
    esac
}

# Purpose: Build the C++ QML helper plugin using CMake and Ninja
build_plugin() {
    log_info "Compiling EasyRiceHelper C++ QML Plugin..."
    
    SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
    PLUGIN_DIR="$SCRIPT_DIR/plugin"
    BUILD_DIR="$PLUGIN_DIR/build"
    TARGET_DIR="$SCRIPT_DIR/shell/EasyRiceHelper"

    if [ "$DRY_RUN" = true ]; then
        echo "cmake -B $BUILD_DIR -S $PLUGIN_DIR -G Ninja -DCMAKE_BUILD_TYPE=Release"
        echo "cmake --build $BUILD_DIR"
        echo "mkdir -p $TARGET_DIR"
        echo "cp -r $BUILD_DIR/EasyRiceHelper/* $TARGET_DIR/"
    else
        # Perform build
        mkdir -p "$BUILD_DIR"
        
        # Configure
        if [ "$VERBOSE" = true ]; then
            cmake -B "$BUILD_DIR" -S "$PLUGIN_DIR" -G Ninja -DCMAKE_BUILD_TYPE=Release
        else
            cmake -B "$BUILD_DIR" -S "$PLUGIN_DIR" -G Ninja -DCMAKE_BUILD_TYPE=Release > /dev/null
        fi
        
        # Compile
        if [ "$VERBOSE" = true ]; then
            cmake --build "$BUILD_DIR"
        else
            cmake --build "$BUILD_DIR" > /dev/null
        fi
        
        # Copy to QML module folder
        mkdir -p "$TARGET_DIR"
        cp -rf "$BUILD_DIR/EasyRiceHelper/"* "$TARGET_DIR/"
        log_ok "C++ QML Plugin compiled and moved to $TARGET_DIR"
    fi
}

# Purpose: Create configuration symlink safely with backup fallback
safe_symlink() {
    local source_path="$1"
    local target_path="$2"

    if [ -L "$target_path" ]; then
        log_info "Symlink already exists for $target_path, updating..."
        if [ "$DRY_RUN" = false ]; then
            rm "$target_path"
            ln -s "$source_path" "$target_path"
        fi
    elif [ -f "$target_path" ] || [ -d "$target_path" ]; then
        log_warn "Existing configuration found at $target_path. Creating backup..."
        if [ "$DRY_RUN" = false ]; then
            mv "$target_path" "${target_path}.bak"
            ln -s "$source_path" "$target_path"
        fi
    else
        log_info "Creating symlink for $target_path..."
        if [ "$DRY_RUN" = false ]; then
            mkdir -p "$(dirname "$target_path")"
            ln -s "$source_path" "$target_path"
        fi
    fi
}

# Purpose: Establish config symlinks, overrides, and fallback files
configure_rice() {
    log_info "Configuring EasyRice layouts and shortcuts..."
    
    SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

    # 1. Quickshell shell configuration symlink
    safe_symlink "$SCRIPT_DIR/shell" "$HOME/.config/quickshell/easyrice"

    # 2. Hyprland configuration symlink
    safe_symlink "$SCRIPT_DIR/config/hypr/hyprland.conf" "$HOME/.config/hypr/hyprland.conf"

    # 3. Foot terminal config symlink
    safe_symlink "$SCRIPT_DIR/config/foot/foot.ini" "$HOME/.config/foot/foot.ini"

    # 4. Starship prompt config symlink
    safe_symlink "$SCRIPT_DIR/config/starship.toml" "$HOME/.config/starship.toml"

    # 5. Copy base tokens configuration
    local tokens_target="$HOME/.config/easyrice/tokens.json"
    if [ ! -f "$tokens_target" ]; then
        log_info "Copying default design tokens to $tokens_target..."
        if [ "$DRY_RUN" = false ]; then
            mkdir -p "$(dirname "$tokens_target")"
            cp "$SCRIPT_DIR/tokens/default-tokens.json" "$tokens_target"
        fi
    fi

    # 6. Copy default dynamic scheme colors to prevent JSON load warnings on first boot
    local fallback_scheme="$HOME/.config/easyrice/schemes/dynamic.json"
    if [ ! -f "$fallback_scheme" ]; then
        log_info "Creating fallback scheme file at $fallback_scheme..."
        if [ "$DRY_RUN" = false ]; then
            mkdir -p "$(dirname "$fallback_scheme")"
            # Extract color object from default tokens using python one-liner
            python3 -c "import json; data=json.load(open('$SCRIPT_DIR/tokens/default-tokens.json')); json.dump(data['colors'], open('$fallback_scheme', 'w'), indent=2)"
        fi
    fi

    # Ensure dynamic.py is executable
    if [ "$DRY_RUN" = false ]; then
        chmod +x "$SCRIPT_DIR/themes/dynamic.py"
    fi
}

# Run Installer Steps
install_deps
build_plugin
configure_rice

log_ok "Installation completed successfully!"
log_info "✨ Done! Run: ${GREEN}qs -c easyrice${NC} to start the shell rice."
