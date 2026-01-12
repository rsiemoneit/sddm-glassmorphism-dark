# Installation & Utility Scripts

This folder contains all scripts for installing, configuring, and managing the SDDM theme.

## Scripts

### 🚀 install.sh
**Automated theme installer**

Handles complete installation including:
- Dependency checks
- Media file validation
- Optional font download
- Theme installation with correct permissions
- SDDM configuration
- Test mode option

**Usage:**
```bash
./install.sh
```

---

### 🗑️ uninstall.sh
**Automated theme uninstaller**

Cleanly removes the theme:
- Removes theme files
- Cleans SDDM configuration
- Creates backups
- Offers alternative theme selection

**Usage:**
```bash
./uninstall.sh
```

---

### 🌤️ set-weather-key.sh
**Weather API key setup helper**

Securely configures Weather API key:
- Prompts for OpenWeather API key
- Stores in `/etc/sddm.conf.d/weather.conf`
- Sets secure permissions (600, root only)
- Enables weather widget automatically

**Usage:**
```bash
./set-weather-key.sh
```

---

## Quick Start

**Install theme:**
```bash
cd scripts
./install.sh
```

**Setup weather (optional):**
```bash
cd scripts
./set-weather-key.sh
```

**Uninstall theme:**
```bash
cd scripts
./uninstall.sh
```

## Script Features

All scripts include:
- ✓ Color-coded output (✓ green, ✗ red, ⚠ yellow, ℹ blue)
- ✓ Interactive prompts with confirmation
- ✓ Automatic backups before changes
- ✓ Error handling and validation
- ✓ sudo usage when needed (never run as root)
- ✓ Comprehensive logging

## Notes

- Run scripts from anywhere - they auto-detect their location
- Never run scripts with `sudo` directly - they request it when needed
- All scripts are idempotent (safe to run multiple times)
- Check script output for any warnings or errors

---

For more information, see:
- [Main README](../README.md)
- [Installation Guide](../docs/INSTALL.md)
- [Weather Setup Guide](../docs/WEATHER_SETUP.md)

