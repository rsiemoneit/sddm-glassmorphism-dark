#!/bin/bash

# Glassmorphism Dark SDDM Theme - Uninstallation Script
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

# Helper functions
print_header() {
    echo -e "${BLUE}================================================${NC}"
    echo -e "${BLUE}  Glassmorphism Dark SDDM Theme Uninstaller${NC}"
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

# Check if theme is installed
check_theme_installed() {
    if [ ! -d "$THEME_DIR" ]; then
        print_error "Theme is not installed at $THEME_DIR"
        exit 1
    fi
    print_success "Theme found at $THEME_DIR"
}

# Remove theme configuration from SDDM
remove_sddm_config() {
    print_info "Removing theme from SDDM configuration..."
    
    local config_files=("/etc/sddm.conf" "/etc/sddm.conf.d/theme.conf")
    local modified=false
    
    for config_file in "${config_files[@]}"; do
        if [ -f "$config_file" ]; then
            if grep -q "Current=${THEME_NAME}" "$config_file"; then
                # Backup config
                sudo cp "$config_file" "${config_file}.backup.$(date +%Y%m%d_%H%M%S)"
                
                # Remove or comment out the Current line
                sudo sed -i "s/^Current=${THEME_NAME}/# Current=${THEME_NAME} # Removed by uninstaller/" "$config_file"
                
                print_success "Removed from $config_file"
                modified=true
            fi
        fi
    done
    
    if [ "$modified" = false ]; then
        print_warning "Theme was not configured in SDDM config files"
    fi
}

# Remove theme files
remove_theme_files() {
    print_warning "This will delete all theme files from $THEME_DIR"
    read -p "Continue? (y/N): " -n 1 -r
    echo
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        sudo rm -rf "$THEME_DIR"
        print_success "Theme files removed"
    else
        print_info "Cancelled"
        exit 0
    fi
}

# List available themes
list_available_themes() {
    print_info "Available SDDM themes:"
    echo ""
    
    if [ -d /usr/share/sddm/themes ]; then
        ls -1 /usr/share/sddm/themes/ | grep -v "${THEME_NAME}" | while read theme; do
            echo "  - $theme"
        done
    fi
    echo ""
}

# Offer to set different theme
offer_alternative_theme() {
    echo ""
    print_info "Would you like to set a different SDDM theme?"
    
    list_available_themes
    
    read -p "Enter theme name (or press Enter to skip): " new_theme
    
    if [ -n "$new_theme" ]; then
        if [ -d "/usr/share/sddm/themes/$new_theme" ]; then
            set_theme "$new_theme"
        else
            print_error "Theme '$new_theme' not found"
        fi
    else
        print_info "No theme selected, SDDM will use default"
    fi
}

# Set a new theme
set_theme() {
    local theme_name=$1
    print_info "Setting theme to: $theme_name"
    
    local config_file="/etc/sddm.conf.d/theme.conf"
    
    if [ ! -f "$config_file" ]; then
        config_file="/etc/sddm.conf"
    fi
    
    if grep -q "^\[Theme\]" "$config_file" 2>/dev/null; then
        sudo sed -i "s/^# Current=.*/Current=${theme_name}/" "$config_file"
        sudo sed -i "s/^Current=.*/Current=${theme_name}/" "$config_file"
    else
        echo -e "\n[Theme]\nCurrent=${theme_name}" | sudo tee -a "$config_file" > /dev/null
    fi
    
    print_success "Theme set to: $theme_name"
}

# Offer to restart SDDM
offer_restart() {
    echo ""
    print_info "Uninstallation complete!"
    echo ""
    echo "Would you like to restart SDDM now?"
    echo "1) Restart SDDM"
    echo "2) Do nothing (restart manually later)"
    read -p "Choice [1-2]: " -n 1 -r
    echo ""
    
    case $REPLY in
        1)
            restart_sddm
            ;;
        2)
            print_info "Remember to restart SDDM to see the changes:"
            echo "  sudo systemctl restart sddm"
            ;;
        *)
            print_warning "Invalid choice"
            ;;
    esac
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

# Main uninstallation flow
main() {
    print_header
    
    check_root
    check_theme_installed
    
    echo ""
    remove_sddm_config
    
    echo ""
    remove_theme_files
    
    offer_alternative_theme
    
    offer_restart
    
    echo ""
    print_success "All done!"
    echo ""
}

# Run main function
main

