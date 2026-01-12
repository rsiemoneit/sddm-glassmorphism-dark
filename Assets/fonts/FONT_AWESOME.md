# Font Awesome for Weather Icons

The weather widget uses Font Awesome 6 Free icons for a professional appearance.

## ✅ Already Included!

**Font Awesome 6 Free Solid is bundled with this theme.**

The font file is located at:
- `Assets/fonts/Font Awesome 6 Free-Solid-900.otf`

**No additional installation required!** The theme automatically loads the font.

## Alternative: System-wide Installation (Optional)

**Arch Linux:**
```bash
sudo pacman -S ttf-font-awesome
```

**Debian/Ubuntu:**
```bash
sudo apt install fonts-font-awesome
```

**Fedora:**
```bash
sudo dnf install fontawesome-fonts
```

**After installation:**
```bash
# Refresh font cache
fc-cache -fv

# Restart SDDM to load fonts
sudo systemctl restart sddm
```

## Manual Installation

If Font Awesome is not available in your package manager:

### Method 1: Download Official Release

```bash
# Download Font Awesome 6 Free
cd /tmp
wget https://use.fontawesome.com/releases/v6.5.1/fontawesome-free-6.5.1-desktop.zip

# Extract
unzip fontawesome-free-6.5.1-desktop.zip

# Install to system
sudo mkdir -p /usr/share/fonts/truetype/font-awesome
sudo cp fontawesome-free-6.5.1-desktop/otfs/*.otf /usr/share/fonts/truetype/font-awesome/

# Update font cache
fc-cache -fv
```

### Method 2: Install to Theme Directory

```bash
# Download and extract as above, then:
cd fontawesome-free-6.5.1-desktop/otfs

# Copy to theme
cp "Font Awesome 6 Free-Solid-900.otf" "/path/to/SDDM Theme/Assets/fonts/"

# Refresh font cache
fc-cache -fv
```

## Verify Font is Working

The font is automatically loaded by the theme via QML FontLoader.

If you want to verify the bundled font file:
```bash
# Check file exists
ls -lh "Assets/fonts/Font Awesome 6 Free-Solid-900.otf"

# Should show ~300KB font file
```

No system-wide installation or font cache updates needed!

## Weather Icons Used

The weather widget uses these Font Awesome icons:

| Weather | Icon | Unicode |
|---------|------|---------|
| Clear day | fa-sun | \uf185 |
| Clear night | fa-moon | \uf186 |
| Few clouds day | fa-cloud-sun | \uf6c4 |
| Few clouds night | fa-cloud-moon | \uf6c3 |
| Cloudy | fa-cloud | \uf0c2 |
| Rain | fa-cloud-showers-heavy | \uf73d |
| Rain day | fa-cloud-sun-rain | \uf740 |
| Thunderstorm | fa-cloud-bolt | \uf76c |
| Snow | fa-snowflake | \uf2dc |
| Mist/Fog | fa-smog | \uf75f |
| Loading | fa-spinner | \uf110 |
| Error | fa-exclamation-triangle | \uf071 |

## Troubleshooting

### Icons show as squares/boxes

**Font not installed:**
```bash
# Check if installed
fc-list | grep -i "font awesome"

# Install if missing
sudo pacman -S ttf-font-awesome  # Arch
```

**SDDM not loading font:**
```bash
# Restart SDDM
sudo systemctl restart sddm

# Or reboot
sudo reboot
```

### Wrong icons displayed

**Wrong Font Awesome version:**
- The theme requires Font Awesome 6 Free Solid
- Font Awesome 5 has different unicode values
- Install Font Awesome 6+

**Wrong font weight:**
- Must use "Solid" variant (Font.Black in QML)
- "Regular" variant won't show all icons

### Fallback to Emoji

If you prefer emoji icons or Font Awesome won't install, you can revert:

Edit `Components/WeatherWidget.qml`:
```qml
// Change this:
font.family: "Font Awesome 6 Free"

// To this:
font.family: config.Font || "Inter"

// And change icon codes back to emoji
```

## Notes

- Font Awesome 6 Free is open source (SIL OFL 1.1 License)
- No API key or internet connection required
- Icons are scalable vectors (crisp at any size)
- Much more professional than emoji
- Consistent across all systems

## Resources

- Font Awesome Website: https://fontawesome.com
- Font Awesome 6 Icons: https://fontawesome.com/icons
- License: https://fontawesome.com/license/free
- GitHub: https://github.com/FortAwesome/Font-Awesome

