# Inter Font Installation

## Download

1. Go to https://rsms.me/inter/
2. Download the latest release (Inter-X.X.zip)
3. Extract the ZIP file
4. Copy `Inter-Regular.otf`, `Inter-Medium.otf`, and `Inter-Bold.otf` to this folder

## Alternative Installation

If you have Inter installed system-wide, SDDM will use it automatically.

On Arch Linux:
```bash
sudo pacman -S inter-font
```

On Debian/Ubuntu:
```bash
sudo apt install fonts-inter
```

## Manual Installation

```bash
# Download and extract
cd /tmp
wget https://github.com/rsms/inter/releases/download/v4.0/Inter-4.0.zip
unzip Inter-4.0.zip -d Inter

# Copy to theme folder
cp Inter/Inter-Regular.otf "Assets/fonts/"
cp Inter/Inter-Medium.otf "Assets/fonts/"
cp Inter/Inter-Bold.otf "Assets/fonts/"
```

If the font files are in this folder, they will be loaded automatically by SDDM.

