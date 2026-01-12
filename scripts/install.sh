#!/bin/bash

# Glassmorphism Dark SDDM Theme - Installation Script
# License: MIT

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
THEME_NAME="glassmorphism-dark"
THEME_DIR="/usr/share/sddm/themes/${THEME_NAME}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Helper functions
print_header() {
    echo -e "${BLUE}================================================${NC}"
    echo -e "${BLUE}  Glassmorphism Dark SDDM Theme Installer${NC}"
    echo -e "${BLUE}================================================${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Check if running as root
check_root() {
    if [ "$EUID" -eq 0 ]; then
        print_error "Please do not run this script as root!"
        print_info "The script will use sudo when needed."
        exit 1
    fi
}

# Check if SDDM is installed
check_sddm() {
    print_info "Checking for SDDM..."
    if command -v sddm &> /dev/null; then
        print_success "SDDM is installed"
        return 0
    else
        print_error "SDDM is not installed"
        print_info "Please install SDDM first:"
        echo "  Arch:        sudo pacman -S sddm"
        echo "  Debian/Ubuntu: sudo apt install sddm"
        echo "  Fedora:      sudo dnf install sddm"
        exit 1
    fi
}

# Check Qt version
check_qt() {
    print_info "Checking Qt version..."
    if command -v qmake &> /dev/null; then
        QT_VERSION=$(qmake --version | grep -oP 'Qt version \K[0-9.]+' || echo "unknown")
        print_success "Qt version: ${QT_VERSION}"
        
        # Check if version is 5.15 or higher
        if [[ $(echo "${QT_VERSION}" | cut -d. -f1) -ge 5 ]] && [[ $(echo "${QT_VERSION}" | cut -d. -f2) -ge 15 ]]; then
            return 0
        else
            print_warning "Qt 5.15+ recommended, you have ${QT_VERSION}"
        fi
    else
        print_warning "Could not detect Qt version"
    fi
}

# Check for required Qt modules
check_qt_modules() {
    print_info "Checking for required Qt modules..."
    
    local missing_modules=()
    
    # This is distribution-specific, we'll just warn the user
    print_warning "Please ensure these packages are installed:"
    echo "  Arch:        qt5-multimedia qt5-graphicaleffects qt5-quickcontrols2"
    echo "  Debian/Ubuntu: qml-module-qtmultimedia qml-module-qtgraphicaleffects qml-module-qtquick-controls2"
    echo "  Fedora:      qt5-qtmultimedia qt5-qtgraphicaleffects qt5-qtquickcontrols2"
    echo ""
}

# Check for background media
check_media() {
    print_info "Checking for background media..."
    
    local has_video=false
    local has_image=false
    
    if [ -f "${SCRIPT_DIR}/Assets/background.mp4" ] && [ -s "${SCRIPT_DIR}/Assets/background.mp4" ]; then
        if file "${SCRIPT_DIR}/Assets/background.mp4" | grep -q "video\|media\|MP4\|MPEG"; then
            print_success "Background video found"
            has_video=true
        fi
    fi
    
    if [ -f "${SCRIPT_DIR}/Assets/background.jpg" ] && [ -s "${SCRIPT_DIR}/Assets/background.jpg" ]; then
        if file "${SCRIPT_DIR}/Assets/background.jpg" | grep -q "image\|JPEG\|JPG"; then
            print_success "Background image found"
            has_image=true
        fi
    fi
    
    if [ "$has_video" = false ] && [ "$has_image" = false ]; then
        print_error "No background media found!"
        print_info "Please add your media files:"
        echo "  Video: ${SCRIPT_DIR}/Assets/background.mp4"
        echo "  Image: ${SCRIPT_DIR}/Assets/background.jpg"
        echo ""
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    elif [ "$has_video" = false ]; then
        print_warning "No video found, only static image will be used"
    elif [ "$has_image" = false ]; then
        print_warning "No fallback image found, video-only mode"
    fi
}

# Offer to download Inter font
offer_font_download() {
    print_info "Checking for Inter font..."
    
    # Check if font is already in theme directory
    if [ -f "${SCRIPT_DIR}/Assets/fonts/Inter-Regular.otf" ]; then
        print_success "Inter font already in theme directory"
        return 0
    fi
    
    # Check if font is installed system-wide
    if fc-list | grep -qi "inter"; then
        print_success "Inter font is installed system-wide"
        return 0
    fi
    
    print_warning "Inter font not found"
    echo ""
    echo "Would you like to download and install Inter font?"
    echo "1) Download to theme directory (recommended)"
    echo "2) Install system-wide (requires sudo)"
    echo "3) Skip (use system default font)"
    read -p "Choice [1-3]: " -n 1 -r
    echo ""
    
    case $REPLY in
        1)
            download_inter_font
            ;;
        2)
            install_inter_system_wide
            ;;
        3)
            print_info "Skipping font installation"
            ;;
        *)
            print_warning "Invalid choice, skipping"
            ;;
    esac
}

# Download Inter font to theme directory
download_inter_font() {
    print_info "Downloading Inter font..."
    
    local temp_dir=$(mktemp -d)
    cd "$temp_dir"
    
    if curl -L "https://github.com/rsms/inter/releases/download/v4.0/Inter-4.0.zip" -o Inter.zip; then
        print_success "Downloaded Inter font"
        
        if command -v unzip &> /dev/null; then
            unzip -q Inter.zip
            mkdir -p "${SCRIPT_DIR}/Assets/fonts"
            cp Inter-Regular.otf "${SCRIPT_DIR}/Assets/fonts/" 2>/dev/null || \
                cp Inter\ Desktop/Inter-Regular.otf "${SCRIPT_DIR}/Assets/fonts/" 2>/dev/null || true
            cp Inter-Medium.otf "${SCRIPT_DIR}/Assets/fonts/" 2>/dev/null || \
                cp Inter\ Desktop/Inter-Medium.otf "${SCRIPT_DIR}/Assets/fonts/" 2>/dev/null || true
            cp Inter-Bold.otf "${SCRIPT_DIR}/Assets/fonts/" 2>/dev/null || \
                cp Inter\ Desktop/Inter-Bold.otf "${SCRIPT_DIR}/Assets/fonts/" 2>/dev/null || true
            print_success "Inter font copied to theme directory"
        else
            print_error "unzip not found, please install unzip"
        fi
    else
        print_error "Failed to download Inter font"
        print_info "You can download it manually from: https://rsms.me/inter/"
    fi
    
    cd "$SCRIPT_DIR"
    rm -rf "$temp_dir"
}

# Install Inter font system-wide (distribution-specific)
install_inter_system_wide() {
    print_info "Detecting distribution..."
    
    if [ -f /etc/arch-release ]; then
        print_info "Arch Linux detected"
        sudo pacman -S --noconfirm inter-font || print_warning "Could not install via pacman"
    elif [ -f /etc/debian_version ]; then
        print_info "Debian/Ubuntu detected"
        sudo apt update && sudo apt install -y fonts-inter || print_warning "Could not install via apt"
    elif [ -f /etc/fedora-release ]; then
        print_info "Fedora detected"
        sudo dnf install -y google-noto-fonts || print_warning "Inter not available, installing Noto"
    else
        print_warning "Unknown distribution, cannot auto-install"
        download_inter_font
    fi
}

# Backup existing theme if present
backup_existing_theme() {
    if [ -d "$THEME_DIR" ]; then
        print_warning "Theme already exists at $THEME_DIR"
        read -p "Create backup? (Y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Nn]$ ]]; then
            local backup_name="${THEME_DIR}.backup.$(date +%Y%m%d_%H%M%S)"
            sudo mv "$THEME_DIR" "$backup_name"
            print_success "Backup created at $backup_name"
        else
            sudo rm -rf "$THEME_DIR"
            print_info "Removed existing theme"
        fi
    fi
}

# Install theme files
install_theme() {
    print_info "Installing theme to $THEME_DIR..."
    
    # Create directory
    sudo mkdir -p "$THEME_DIR"
    
    # Copy all files
    sudo cp -r "${SCRIPT_DIR}"/* "$THEME_DIR/"
    
    # Remove unnecessary files
    sudo rm -f "$THEME_DIR/install.sh"
    sudo rm -f "$THEME_DIR/.gitignore"
    sudo rm -f "$THEME_DIR/INSTALL.md"
    
    # Set permissions
    sudo chown -R root:root "$THEME_DIR"
    sudo chmod -R 755 "$THEME_DIR"
    
    print_success "Theme files installed"
}

# Configure SDDM
configure_sddm() {
    print_info "Configuring SDDM..."
    
    local config_file=""
    
    # Check for existing config
    if [ -f /etc/sddm.conf ]; then
        config_file="/etc/sddm.conf"
    elif [ -d /etc/sddm.conf.d ]; then
        config_file="/etc/sddm.conf.d/theme.conf"
    else
        sudo mkdir -p /etc/sddm.conf.d
        config_file="/etc/sddm.conf.d/theme.conf"
    fi
    
    # Check if theme is already configured
    if grep -q "Current=${THEME_NAME}" "$config_file" 2>/dev/null; then
        print_success "Theme already configured in $config_file"
        return 0
    fi
    
    # Backup existing config
    if [ -f "$config_file" ]; then
        sudo cp "$config_file" "${config_file}.backup.$(date +%Y%m%d_%H%M%S)"
        print_info "Backed up existing config"
    fi
    
    # Add or modify theme setting
    if [ -f "$config_file" ] && grep -q "^\[Theme\]" "$config_file"; then
        # Theme section exists, update Current value
        sudo sed -i "s/^Current=.*/Current=${THEME_NAME}/" "$config_file"
    else
        # Add new Theme section
        echo -e "\n[Theme]\nCurrent=${THEME_NAME}" | sudo tee -a "$config_file" > /dev/null
    fi
    
    print_success "SDDM configured to use ${THEME_NAME}"
    echo "  Config file: $config_file"
}

# Offer to test theme
offer_test() {
    echo ""
    print_info "Installation complete!"
    echo ""
    echo "What would you like to do now?"
    echo "1) Test theme in preview mode (recommended)"
    echo "2) Restart SDDM now"
    echo "3) Do nothing (restart SDDM manually later)"
    read -p "Choice [1-3]: " -n 1 -r
    echo ""
    
    case $REPLY in
        1)
            test_theme
            ;;
        2)
            restart_sddm
            ;;
        3)
            print_info "Remember to restart SDDM to see the changes:"
            echo "  sudo systemctl restart sddm"
            ;;
        *)
            print_warning "Invalid choice"
            ;;
    esac
}

# Test theme
test_theme() {
    print_info "Testing theme..."
    print_warning "Video backgrounds may not work in test mode"
    echo ""
    
    if command -v sddm-greeter &> /dev/null; then
        sddm-greeter --test-mode --theme "$THEME_DIR"
    else
        print_error "sddm-greeter not found"
    fi
}

# Restart SDDM
restart_sddm() {
    print_warning "This will close your desktop session!"
    read -p "Are you sure you want to restart SDDM? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "Restarting SDDM..."
        sudo systemctl restart sddm
    else
        print_info "Cancelled. Restart manually with: sudo systemctl restart sddm"
    fi
}

# Main installation flow
main() {
    print_header
    
    check_root
    check_sddm
    check_qt
    check_qt_modules
    
    echo ""
    check_media
    
    echo ""
    offer_font_download
    
    echo ""
    backup_existing_theme
    
    echo ""
    install_theme
    
    echo ""
    configure_sddm
    
    echo ""
    offer_test
    
    echo ""
    print_success "All done!"
echo ""
print_info "For customization, edit: ${THEME_DIR}/theme.conf"
print_info "For documentation, see:"
echo "  • Main: ${SCRIPT_DIR}/README.md"
echo "  • Guides: ${SCRIPT_DIR}/docs/"
echo "  • Scripts: ${SCRIPT_DIR}/scripts/"
echo ""
}

# Run main function
main

