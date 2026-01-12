# Quick Installation Guide

## Automated Installation (Recommended)

The easiest way to install is using the included script:

```bash
# Navigate to theme directory
cd "/path/to/SDDM Theme"

# Add your media files
cp your-video.mp4 Assets/background.mp4
cp your-image.jpg Assets/background.jpg

# Run installer
./scripts/install.sh
```

The script handles everything automatically!

---

## Manual Installation

### 1. Prerequisites

```bash
# Arch Linux
sudo pacman -S sddm qt5-multimedia qt5-graphicaleffects qt5-quickcontrols2 inter-font

# Debian/Ubuntu
sudo apt install sddm qml-module-qtmultimedia qml-module-qtgraphicaleffects \
                 qml-module-qtquick-controls2 fonts-inter

# Fedora
sudo dnf install sddm qt5-qtmultimedia qt5-qtgraphicaleffects \
                 qt5-qtquickcontrols2 google-noto-fonts
```

### 2. Add Your Media Files

```bash
# Add your background video and fallback image
cp /path/to/your/video.mp4 "Assets/background.mp4"
cp /path/to/your/image.jpg "Assets/background.jpg"
```

### 3. Install Theme

```bash
# Copy to SDDM themes directory
sudo cp -r . /usr/share/sddm/themes/glassmorphism-dark

# Set permissions
sudo chown -R root:root /usr/share/sddm/themes/glassmorphism-dark
sudo chmod -R 755 /usr/share/sddm/themes/glassmorphism-dark
```

### 4. Configure SDDM

```bash
# Create or edit SDDM config
sudo mkdir -p /etc/sddm.conf.d
echo "[Theme]
Current=glassmorphism-dark" | sudo tee /etc/sddm.conf.d/theme.conf
```

### 5. Apply Changes

```bash
# Restart SDDM
sudo systemctl restart sddm

# Or reboot
sudo reboot
```

### Testing (Optional)

```bash
# Preview without restarting SDDM
sddm-greeter --test-mode --theme /usr/share/sddm/themes/glassmorphism-dark
```

**Note:** Video backgrounds may not work in test mode.

## Customization

### Change Accent Color

```bash
# Edit theme configuration
sudo nano /usr/share/sddm/themes/glassmorphism-dark/theme.conf

# Change AccentColor to your preference:
# Charcoal Gray (default): #7F8C8D
# Blue: #0984E3
# Green: #00B894
# Red: #D63031
# Or use any hex color!

# Restart SDDM to see changes
sudo systemctl restart sddm
```

### Setup Weather Widget (Optional)

**Quick Setup:**
```bash
cd "/path/to/SDDM Theme"
./scripts/set-weather-key.sh
```

**What it does:**
- Prompts for your OpenWeather API key (get free at openweathermap.org/api)
- Stores it **permanently** in `/etc/sddm.conf.d/weather.conf`
- Secures it with root-only permissions
- Persists across reboots and updates

**Manual Setup:**
```bash
sudo mkdir -p /etc/sddm.conf.d
sudo nano /etc/sddm.conf.d/weather.conf
```
Add:
```ini
[General]
GreeterEnvironment=SDDM_WEATHER_API_KEY=your_api_key_here
```
Then:
```bash
sudo chmod 600 /etc/sddm.conf.d/weather.conf
sudo systemctl restart sddm
```

---

For detailed information, see [README.md](README.md)

