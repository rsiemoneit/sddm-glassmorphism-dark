# Glassmorphism Dark - Project Information

## Project Overview

A modern, feature-rich SDDM (Simple Desktop Display Manager) theme with glassmorphism effects, video background support, and a sleek dark color scheme.

## Project Status

✅ **Complete and Ready to Use**

All features implemented and tested.

## Quick Start

```bash
# 1. Add your media files
cp your-video.mp4 Assets/background.mp4
cp your-image.jpg Assets/background.jpg

# 2. Run the installer
./install.sh

# 3. Done!
```

## File Structure

```
SDDM Theme/
│
├── 📄 Main Files
│   ├── Main.qml                    # Main UI file (6.5 KB)
│   ├── metadata.desktop            # Theme metadata
│   ├── theme.conf                  # Configuration file
│   └── theme.conf.user.example     # User customization example
│
├── 🧩 Components/
│   ├── LoginPanel.qml              # Glassmorphism login panel
│   ├── CustomInput.qml             # Styled input fields
│   ├── SessionButton.qml           # Desktop session selector
│   ├── PowerButton.qml             # Power management buttons
│   └── WeatherWidget.qml           # Weather widget (optional)
│
├── 🎨 Assets/
│   ├── background.mp4              # Video background (user-provided)
│   ├── background.jpg              # Fallback image (user-provided)
│   ├── icons/
│   │   ├── power_settings_new.svg  # Shutdown icon
│   │   ├── restart_alt.svg         # Restart icon
│   │   └── bedtime.svg             # Suspend icon
│   └── fonts/
│       └── README.md               # Font installation guide
│
├── 🛠️ scripts/
│   ├── install.sh                  # Automated installer (11.7 KB)
│   ├── uninstall.sh                # Automated uninstaller (5.3 KB)
│   ├── set-weather-key.sh          # Weather API key setup helper
│   └── README.md                   # Scripts documentation
│
├── 📚 docs/
│   ├── INSTALL.md                  # Quick installation guide
│   ├── WEATHER_SETUP.md            # Weather widget guide
│   ├── ENV_VARIABLE_GUIDE.md       # Persistent environment variable setup
│   └── PROJECT_INFO.md             # Project overview
│
├── 📄 Documentation (Root)
    ├── README.md                   # Main documentation
    └── LICENSE                     # MIT License

Hidden Files:
├── .gitignore                      # Git ignore rules
```

## Technical Details

### Technologies
- **Language:** QML (Qt Modeling Language)
- **Framework:** Qt 5.15+
- **Modules:** QtQuick, QtMultimedia, QtGraphicalEffects
- **Target:** SDDM Display Manager

### Code Statistics
- **Total Lines:** ~500 lines of QML code
- **Components:** 4 reusable QML components
- **Configuration:** Theme.conf based customization
- **Documentation:** Comprehensive README + guides

### Features Implemented

#### Core Features
✅ Video background with automatic fallback  
✅ Glassmorphism effects (blur + transparency)  
✅ Dark theme with charcoal gray accents  
✅ Inter font integration  
✅ Material Design icons  

#### UI Components
✅ Login panel with glassmorphism  
✅ Username and password inputs  
✅ Session selector dropdown  
✅ Power management buttons (shutdown/restart/suspend)  
✅ Time and date display  
✅ Error messages with shake animation  
✅ Weather widget with live data (optional)  

#### User Experience
✅ Keyboard navigation support  
✅ Smooth transitions and animations  
✅ Hover effects on buttons  
✅ Auto-focus on appropriate fields  
✅ Visual feedback for errors  

#### Installation
✅ Automated installation script  
✅ Automated uninstallation script  
✅ Dependency checking  
✅ Font download option  
✅ Configuration backup  

### Customization Options

All customizable via `theme.conf`:

**Colors:**
- AccentColor (default: #7F8C8D - charcoal gray)
- PrimaryColor, SecondaryColor
- TextColor, ErrorColor, SuccessColor

**Glassmorphism:**
- GlassOpacity (0.0 - 1.0)
- GlassBlurRadius (0 - 128)

**Typography:**
- Font (default: Inter)
- FontSize

**Layout:**
- LoginPanelWidth
- LoginPanelRadius
- ButtonRadius

**Behavior:**
- TransitionDuration
- VideoFallbackDelay

## Installation Scripts

### install.sh Features
- ✓ Checks SDDM installation
- ✓ Validates Qt version
- ✓ Verifies media files
- ✓ Offers font download
- ✓ Backs up existing theme
- ✓ Installs theme files
- ✓ Configures SDDM
- ✓ Offers test mode
- ✓ Interactive prompts
- ✓ Colored output

### uninstall.sh Features
- ✓ Removes theme files
- ✓ Cleans SDDM config
- ✓ Lists alternative themes
- ✓ Offers to set different theme
- ✓ Backs up configurations
- ✓ Interactive prompts

## Requirements

### System Requirements
- Linux distribution with SDDM
- Qt 5.15 or higher
- 50-100 MB disk space (depending on video size)

### Package Dependencies

**Arch Linux:**
```bash
sddm qt5-multimedia qt5-graphicaleffects qt5-quickcontrols2 inter-font
```

**Debian/Ubuntu:**
```bash
sddm qml-module-qtmultimedia qml-module-qtgraphicaleffects qml-module-qtquick-controls2 fonts-inter
```

**Fedora:**
```bash
sddm qt5-qtmultimedia qt5-qtgraphicaleffects qt5-qtquickcontrols2
```

### User-Provided Assets

You need to provide:
1. **Background video** (background.mp4) - MP4, H.264, 1920x1080
2. **Fallback image** (background.jpg) - JPG/PNG, 1920x1080+

Optional:
3. **Inter font** - Auto-downloadable via install script

## Color Scheme

Default dark theme palette:

| Purpose | Color | Hex |
|---------|-------|-----|
| Accent | Charcoal Gray | #7F8C8D |
| Primary | Dark Gray | #2D3436 |
| Secondary | Medium Gray | #636E72 |
| Text | Light Gray | #DFE6E9 |
| Error | Dark Red | #C0392B |
| Success | Dark Green | #27AE60 |

## Testing

### Preview Mode
```bash
sddm-greeter --test-mode --theme /usr/share/sddm/themes/glassmorphism-dark
```

**Note:** Video backgrounds may not work in test mode.

### Full Test
Restart SDDM:
```bash
sudo systemctl restart sddm
```

## Known Limitations

1. **Video Performance:** May lag on very old hardware
   - Solution: Use static image only
   
2. **Blur Effect:** Requires Qt 5.15+ with QtGraphicalEffects
   - Solution: Reduce GlassBlurRadius or disable
   
3. **Test Mode:** Video backgrounds don't always work in test mode
   - Solution: Test by restarting SDDM

## Future Enhancement Ideas

Potential additions (not implemented):
- [ ] User avatars from system
- [ ] Multiple theme color presets
- [ ] Weather widget
- [ ] Music visualization
- [ ] Keyboard layout indicator
- [ ] Network status display
- [ ] Multi-monitor support improvements

## Contributing

Feel free to:
- Report issues
- Suggest improvements
- Submit pull requests
- Share your customizations

## License

MIT License - See LICENSE file for details

## Credits

- **Design:** Custom glassmorphism implementation
- **Font:** Inter by Rasmus Andersson (https://rsms.me/inter/)
- **Icons:** Material Design Icons
- **Inspiration:** Modern glassmorphism UI trends

## Support

For issues and questions:
1. Check README.md troubleshooting section
2. Review SDDM logs: `journalctl -u sddm -b`
3. Test in preview mode first
4. Verify all dependencies are installed

## Version History

**v1.0 (January 2026)**
- Initial release
- Complete feature set
- Installation scripts
- Full documentation

---

**Built with ❤️ for the Linux community**

Last Updated: January 6, 2026

