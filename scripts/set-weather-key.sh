#!/bin/bash

# Helper script to set Weather API key as environment variable
# This is more secure than storing it in theme.conf

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}  Weather API Key Setup (Environment Variable)${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    echo -e "${RED}✗${NC} Please do not run this script as root!"
    echo -e "${BLUE}ℹ${NC} The script will use sudo when needed."
    exit 1
fi

# Prompt for API key
echo -e "${BLUE}ℹ${NC} Enter your OpenWeather API key:"
echo -e "${BLUE}ℹ${NC} (Get one for free at: https://openweathermap.org/api)"
echo ""
read -p "API Key: " API_KEY

if [ -z "$API_KEY" ]; then
    echo -e "${RED}✗${NC} No API key provided!"
    exit 1
fi

echo ""
echo -e "${BLUE}ℹ${NC} Setting up environment variable..."

# Create SDDM config directory if it doesn't exist
sudo mkdir -p /etc/sddm.conf.d

# Create weather config file
CONFIG_FILE="/etc/sddm.conf.d/weather.conf"

echo "[General]" | sudo tee "$CONFIG_FILE" > /dev/null
echo "GreeterEnvironment=SDDM_WEATHER_API_KEY=$API_KEY" | sudo tee -a "$CONFIG_FILE" > /dev/null

# Set restrictive permissions (only root can read)
sudo chmod 600 "$CONFIG_FILE"
sudo chown root:root "$CONFIG_FILE"

echo -e "${GREEN}✓${NC} API key saved to: $CONFIG_FILE"
echo -e "${GREEN}✓${NC} Permissions set to 600 (root only)"

# Check if weather is enabled in theme.conf
THEME_CONF="/usr/share/sddm/themes/glassmorphism-dark/theme.conf"

if [ -f "$THEME_CONF" ]; then
    if grep -q "^WeatherEnabled=true" "$THEME_CONF"; then
        echo -e "${GREEN}✓${NC} Weather widget is already enabled"
    else
        echo ""
        echo -e "${YELLOW}⚠${NC} Weather widget is not enabled in theme.conf"
        read -p "Enable it now? (Y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Nn]$ ]]; then
            sudo sed -i 's/^WeatherEnabled=.*/WeatherEnabled=true/' "$THEME_CONF" || \
            echo "WeatherEnabled=true" | sudo tee -a "$THEME_CONF" > /dev/null
            echo -e "${GREEN}✓${NC} Weather widget enabled"
        fi
    fi
fi

echo ""
echo ""
echo -e "${GREEN}✓${NC} Setup complete!"
echo ""
echo -e "${GREEN}✓${NC} API key is now stored PERMANENTLY in:"
echo "  $CONFIG_FILE"
echo ""
echo -e "${GREEN}✓${NC} This configuration will persist across:"
echo "  • System reboots"
echo "  • SDDM restarts"
echo "  • Theme updates"
echo ""
echo -e "${BLUE}ℹ${NC} To apply changes, restart SDDM:"
echo "  sudo systemctl restart sddm"
echo ""
echo -e "${BLUE}ℹ${NC} To view your config:"
echo "  sudo cat $CONFIG_FILE"
echo ""
echo -e "${BLUE}ℹ${NC} To update the API key later:"
echo "  • Run this script again, or"
echo "  • Edit manually: sudo nano $CONFIG_FILE"
echo ""

