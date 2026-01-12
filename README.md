# Glassmorphism Dark - SDDM Theme

A modern SDDM login theme featuring video backgrounds, glassmorphism effects, and a sleek dark color scheme.

![Theme Preview](preview.png)

## 📚 Quick Links

| Category | Link | Description |
|----------|------|-------------|
| 🚀 **Install** | [scripts/install.sh](scripts/) | Automated installer |
| 📖 **Docs** | [docs/](docs/) | Full documentation |
| 🌤️ **Weather** | [docs/WEATHER_SETUP.md](docs/WEATHER_SETUP.md) | Weather widget setup |
| 🔐 **Security** | [docs/ENV_VARIABLE_GUIDE.md](docs/ENV_VARIABLE_GUIDE.md) | Environment variables |

## Features

✨ **Modern Design**
- Glassmorphism effects with blur
- Dark theme with charcoal gray accents
- Smooth animations and transitions

🎥 **Video Background**
- Support for video backgrounds (MP4)
- Automatic fallback to static image
- Optimized for performance

🎨 **Customizable**
- Easy configuration via `theme.conf`
- Custom colors, fonts, and timings
- User-friendly settings

⌨️ **User Experience**
- Keyboard navigation support
- Session selector
- Power management buttons (shutdown, restart, suspend)
- Error messages with visual feedback
- Weather widget (optional, requires API key)

## Requirements

- SDDM (Simple Desktop Display Manager)
- Qt 5.15 or higher
- QtMultimedia module
- QtGraphicalEffects module

### Check Qt Version

```bash
qmake --version
```

### Install Dependencies

**Arch Linux:**
```bash
sudo pacman -S sddm qt5-multimedia qt5-graphicaleffects qt5-quickcontrols2
```

**Debian/Ubuntu:**
```bash
sudo apt install sddm qml-module-qtmultimedia qml-module-qtgraphicaleffects \
                 qml-module-qtquick-controls2
```

**Fedora:**
```bash
sudo dnf install sddm qt5-qtmultimedia qt5-qtgraphicaleffects qt5-qtquickcontrols2
```

**Note:** Font Awesome is bundled with the theme - no separate installation needed!

## Installation

### Quick Install (Recommended)

The easiest way to install the theme is using the included installation script:

```bash
# Navigate to the theme directory
cd "/path/to/SDDM Theme"

# Add your background media first
cp your-video.mp4 Assets/background.mp4
cp your-image.jpg Assets/background.jpg

# Run the installer
./scripts/install.sh
```

The script will:
- ✓ Check all requirements
- ✓ Offer to download Inter font
- ✓ Install the theme
- ✓ Configure SDDM
- ✓ Offer to test the theme

### Manual Installation

If you prefer to install manually:

#### 1. Download/Clone the Theme

```bash
cd /tmp
git clone <your-repo-url> glassmorphism-dark
# Or download and extract the ZIP
```

#### 2. Prepare Assets

**Background Video & Image:**
```bash
# Add your background video (MP4, H.264 codec recommended)
cp your-video.mp4 glassmorphism-dark/Assets/background.mp4

# Add fallback image (JPG or PNG)
cp your-image.jpg glassmorphism-dark/Assets/background.jpg
```

**Inter Font (Recommended):**

Option A - System-wide installation:
```bash
# Arch
sudo pacman -S inter-font

# Debian/Ubuntu
sudo apt install fonts-inter
```

Option B - Theme-specific installation:
```bash
# Download Inter font
cd /tmp
wget https://github.com/rsms/inter/releases/download/v4.0/Inter-4.0.zip
unzip Inter-4.0.zip -d Inter

# Copy to theme
cp Inter/Inter-Regular.otf glassmorphism-dark/Assets/fonts/
cp Inter/Inter-Medium.otf glassmorphism-dark/Assets/fonts/
cp Inter/Inter-Bold.otf glassmorphism-dark/Assets/fonts/
```

#### 3. Install Theme

```bash
# Copy theme to SDDM themes directory
sudo cp -r glassmorphism-dark /usr/share/sddm/themes/

# Set correct permissions
sudo chown -R root:root /usr/share/sddm/themes/glassmorphism-dark
sudo chmod -R 755 /usr/share/sddm/themes/glassmorphism-dark
```

#### 4. Enable Theme

Edit SDDM configuration:

```bash
sudo nano /etc/sddm.conf
```

Add or modify the `[Theme]` section:

```ini
[Theme]
Current=glassmorphism-dark
```

If `/etc/sddm.conf` doesn't exist, create it or use:

```bash
sudo mkdir -p /etc/sddm.conf.d
sudo nano /etc/sddm.conf.d/theme.conf
```

```ini
[Theme]
Current=glassmorphism-dark
```

#### 5. Restart SDDM

```bash
sudo systemctl restart sddm
```

Or reboot your system.

## Testing Before Installation

You can preview the theme without restarting SDDM:

```bash
sddm-greeter --test-mode --theme /usr/share/sddm/themes/glassmorphism-dark
```

**Note:** Test mode may not show all features correctly (especially video backgrounds).

## Uninstallation

To remove the theme, use the uninstall script:

```bash
cd "/path/to/SDDM Theme"
./scripts/uninstall.sh
```

Or manually:

```bash
# Remove theme files
sudo rm -rf /usr/share/sddm/themes/glassmorphism-dark

# Edit SDDM config and change/remove the Current= line
sudo nano /etc/sddm.conf

# Restart SDDM
sudo systemctl restart sddm
```

## Customization

### Quick Start - Change Accent Color

The easiest way to customize the theme is to change the accent color:

```bash
# Edit the theme configuration
sudo nano /usr/share/sddm/themes/glassmorphism-dark/theme.conf

# Find the line:
AccentColor=#7F8C8D

# Change it to your preferred color, for example:
AccentColor=#0984E3  # Blue
AccentColor=#00B894  # Green
AccentColor=#D63031  # Red

# Save and restart SDDM
sudo systemctl restart sddm
```

### Full Customization

Edit `/usr/share/sddm/themes/glassmorphism-dark/theme.conf` to customize:

### Colors

```ini
[General]
AccentColor=#7F8C8D          # Charcoal gray accent (default)
PrimaryColor=#2D3436         # Dark background
TextColor=#DFE6E9            # Light text
ErrorColor=#C0392B           # Error messages
SuccessColor=#27AE60         # Success messages
```

**Popular Color Schemes:**

| Color | Hex Code | Preview |
|-------|----------|---------|
| Charcoal Gray (default) | `#7F8C8D` | ⚫ Minimalist, elegant |
| Blue | `#0984E3` | 🔵 Professional, calm |
| Cyan | `#00CEC9` | 🩵 Fresh, vibrant |
| Green | `#00B894` | 🟢 Nature, growth |
| Red | `#D63031` | 🔴 Bold, energetic |
| Orange | `#E17055` | 🟠 Warm, friendly |
| Pink | `#FD79A8` | 🩷 Playful, soft |
| Yellow | `#FDCB6E` | 🟡 Bright, cheerful |

**Example:**
```ini
# In theme.conf, change this line:
AccentColor=#7F8C8D    # Charcoal Gray (default)

# To your preferred color:
AccentColor=#0984E3    # Blue
```

**Where the accent color is used:**
- Login button background
- Input field borders (when focused)
- Session selector checkmark
- Power button hover glow effects
- Selected items highlighting

### Background

```ini
Background="background.mp4"          # Video file
BackgroundFallback="background.jpg"  # Fallback image
```

To use only a static image (no video):
```ini
Background="background.jpg"
BackgroundFallback="background.jpg"
```

### Font

```ini
Font=Inter
FontSize=12
```

### Glass Effect

```ini
GlassOpacity=0.6        # 0.0 to 1.0
GlassBlurRadius=64      # Higher = more blur
```

### UI Dimensions

```ini
LoginPanelWidth=400
LoginPanelRadius=20     # Rounded corners
ButtonRadius=10
```

### Weather Widget (Optional)

The theme includes an optional weather widget that shows current temperature and conditions.

**Setup:**

1. Get a free API key from [OpenWeather](https://openweathermap.org/api):
   - Sign up for free account
   - Go to API keys section
   - Copy your API key

2. Configure the API key (three options):

**Option A: Helper Script (Easiest & Secure):**
```bash
./scripts/set-weather-key.sh
```
The script will prompt for your API key and set it up **permanently** in a secure location.

**Option B: Manual Environment Variable (Permanent & Secure):**
```bash
# Create persistent config file
sudo mkdir -p /etc/sddm.conf.d
sudo nano /etc/sddm.conf.d/weather.conf
```
```ini
[General]
GreeterEnvironment=SDDM_WEATHER_API_KEY=YOUR_API_KEY_HERE
```
```bash
# Set secure permissions (root only)
sudo chmod 600 /etc/sddm.conf.d/weather.conf
```
This configuration **persists across reboots**.

**Option C: Config File (Simpler but less secure):**
```bash
sudo nano /usr/share/sddm/themes/glassmorphism-dark/theme.conf
```
```ini
[General]
WeatherEnabled=true
WeatherApiKey=YOUR_API_KEY_HERE
WeatherLocation=Berlin,DE
WeatherUnits=metric
WeatherUpdateInterval=30
```

**Configuration options:**
- `WeatherEnabled`: true/false (required)
- `WeatherApiKey`: Your OpenWeather API key (or use `SDDM_WEATHER_API_KEY` env variable) (required)
- `WeatherLocation`: City,CountryCode (e.g., "London,GB", "New York,US")
- `WeatherUnits`: metric (Celsius) or imperial (Fahrenheit)
- `WeatherUpdateInterval`: Update frequency in minutes (default: 30)

**⚠️ Important:** The weather widget requires:
1. `WeatherEnabled=true` in theme.conf
2. Valid API key (via env variable OR config file)
3. Font Awesome 6 Free (✅ bundled with theme)

**Security Note:**
Using environment variable (`SDDM_WEATHER_API_KEY`) is more secure as the key is stored in a root-only readable file (`/etc/sddm.conf.d/weather.conf`) instead of the world-readable theme config. This setting is **permanent** and survives reboots.

**Features:**
- Shows temperature + weather icon
- Auto-updates every 30 minutes (configurable)
- Click to manually refresh
- Hover for more details
- Graceful fallback if no internet connection

**📖 Detailed Guides:**
- Full setup guide: [WEATHER_SETUP.md](docs/WEATHER_SETUP.md)
- Environment variable details: [ENV_VARIABLE_GUIDE.md](docs/ENV_VARIABLE_GUIDE.md)

### User Overrides

Create `theme.conf.user` in the same directory to override settings without modifying the original `theme.conf`:

```bash
sudo nano /usr/share/sddm/themes/glassmorphism-dark/theme.conf.user
```

```ini
[General]
AccentColor=#FF6B6B
Font=Roboto
WeatherEnabled=true
WeatherApiKey=your_key_here
```

## Troubleshooting

### Video Doesn't Play

1. **Check Qt Multimedia codecs:**
   ```bash
   # Install additional codecs
   sudo pacman -S gst-plugins-good gst-plugins-bad gst-plugins-ugly  # Arch
   sudo apt install gstreamer1.0-plugins-good gstreamer1.0-plugins-bad  # Debian/Ubuntu
   ```

2. **Convert video to compatible format:**
   ```bash
   ffmpeg -i input.mp4 -vcodec libx264 -acodec aac -vf scale=1920:1080 background.mp4
   ```

3. **Fallback will be used automatically** if video fails

### Theme Doesn't Load

1. **Check permissions:**
   ```bash
   ls -la /usr/share/sddm/themes/glassmorphism-dark
   ```

2. **Check SDDM logs:**
   ```bash
   journalctl -u sddm -b
   ```

3. **Verify Qt version:**
   ```bash
   qmake --version  # Should be 5.15 or higher
   ```

### Blur Effect Not Working

- Requires Qt 5.15+ with QtGraphicalEffects
- Try reducing `GlassBlurRadius` in `theme.conf`
- Check if your GPU drivers support the effect

### Font Looks Wrong

1. Install Inter font system-wide (see Installation section)
2. Or copy font files to `Assets/fonts/`
3. Clear font cache: `fc-cache -fv`

### Login Panel Too Small/Large

Adjust in `theme.conf`:
```ini
LoginPanelWidth=500  # Increase for larger panel
FontSize=14          # Increase for larger text
```

### Weather Widget Not Working

1. **Check API key:**
   ```bash
   # Make sure key is correct and not expired
   curl "https://api.openweathermap.org/data/2.5/weather?q=London&appid=YOUR_KEY"
   ```

2. **Check internet connection:**
   - Widget requires internet access
   - Shows "⚠️ No connection" if offline

3. **Check location format:**
   ```ini
   # Correct formats:
   WeatherLocation=Berlin,DE
   WeatherLocation=New York,US
   WeatherLocation=London
   ```

4. **Check logs:**
   ```bash
   journalctl -u sddm -b | grep -i weather
   ```

5. **API limits:**
   - Free tier: 60 calls/minute, 1,000,000 calls/month
   - Default update interval: 30 minutes (2 calls/hour)

## Performance Tips

1. **Optimize video:**
   - Keep video under 30MB
   - Use 1080p maximum resolution
   - 30fps is sufficient
   - 10-30 seconds loop length

2. **Reduce blur on slow systems:**
   ```ini
   GlassBlurRadius=32  # Lower value
   ```

3. **Use static image instead:**
   ```ini
   Background="background.jpg"
   ```

## File Structure

```
glassmorphism-dark/
├── metadata.desktop          # Theme metadata
├── Main.qml                  # Main UI file
├── theme.conf               # Configuration
├── theme.conf.user          # User overrides (optional)
├── Components/
│   ├── LoginPanel.qml       # Glassmorphism login panel
│   ├── CustomInput.qml      # Input field component
│   ├── SessionButton.qml    # Session selector
│   ├── PowerButton.qml      # Power management buttons
│   └── WeatherWidget.qml    # Weather widget (optional)
├── Assets/
│   ├── background.mp4       # Background video
│   ├── background.jpg       # Fallback image
│   ├── icons/              # SVG icons
│   │   ├── power_settings_new.svg
│   │   ├── restart_alt.svg
│   │   └── bedtime.svg
│   └── fonts/              # Font files (optional)
│       └── Inter-*.otf
├── docs/                   # Documentation folder
│   ├── INSTALL.md          # Quick installation guide  
│   ├── WEATHER_SETUP.md    # Weather widget setup guide
│   ├── ENV_VARIABLE_GUIDE.md # Environment variable guide
│   └── PROJECT_INFO.md     # Project information
├── scripts/                # Installation & utility scripts
│   ├── install.sh          # Automated installer
│   ├── uninstall.sh        # Automated uninstaller
│   └── set-weather-key.sh  # Weather API key setup
└── README.md               # This file
```

## Recommended Resources

### Background Videos/Images
- [Pexels](https://www.pexels.com/videos/) - Free stock videos
- [Unsplash](https://unsplash.com/) - Free high-quality images
- [Pixabay](https://pixabay.com/videos/) - Free videos and images

### Color Schemes
- Use [Coolors](https://coolors.co/) to generate matching color schemes
- Edit `AccentColor` and other colors in `theme.conf`

## License

MIT License - Feel free to modify and distribute

## Credits

- **Font:** [Inter by Rasmus Andersson](https://rsms.me/inter/)
- **Icons:** Material Design Icons
- **Design:** Inspired by modern glassmorphism UI trends

## Contributing

Feel free to open issues or submit pull requests with improvements!

## Screenshots

### Login Screen
*Add your screenshot here*

### Session Selector
*Add your screenshot here*

### Power Options
*Add your screenshot here*

---

## 📖 Additional Documentation

This README covers the basics. For more detailed information, check out:

| Document | Description |
|----------|-------------|
| **[docs/INSTALL.md](docs/INSTALL.md)** | Quick installation guide with all commands |
| **[docs/WEATHER_SETUP.md](docs/WEATHER_SETUP.md)** | Complete weather widget setup guide |
| **[docs/ENV_VARIABLE_GUIDE.md](docs/ENV_VARIABLE_GUIDE.md)** | Environment variable configuration |
| **[docs/PROJECT_INFO.md](docs/PROJECT_INFO.md)** | Project statistics and details |

---

**Enjoy your new SDDM theme! 🎨**

For issues or questions, please open an issue on GitHub.

