# Weather Widget Setup Guide

## Prerequisites

**⚠️ Required for Weather Widget to Work:**

1. ✅ **WeatherEnabled=true** in theme.conf
2. ✅ **Valid API Key** (environment variable OR config file)
3. ✅ **Font Awesome 6 Free** - ✅ **Already bundled with theme!**

If WeatherEnabled or API key is missing, the widget will not display.

## Step 1: Get OpenWeather API Key

1. **Visit OpenWeather:**
   - Go to https://openweathermap.org/api
   - Click "Sign Up" (top right)

2. **Create Account:**
   - Enter email and password
   - Verify your email address

3. **Get API Key:**
   - After login, go to https://home.openweathermap.org/api_keys
   - Your default API key is already created
   - Or click "Generate" for a new key
   - **Copy the API key** (you'll need it)

4. **Wait for Activation:**
   - New API keys take ~10-15 minutes to activate
   - You'll receive an email when ready

## Step 2: Configure Theme

You have **two options** for setting the API key:

### Option A: Environment Variable (Recommended - More Secure)

This method stores the API key **permanently** in a secure, root-only readable file.

#### Method 1: Using Helper Script (Easiest)

```bash
cd "/path/to/SDDM Theme"
./scripts/set-weather-key.sh
```

The script automatically creates the persistent configuration.

#### Method 2: Manual Setup (Persistent)

1. **Create SDDM environment file (permanent location):**
   ```bash
   sudo mkdir -p /etc/sddm.conf.d
   sudo nano /etc/sddm.conf.d/weather.conf
   ```

2. **Add environment variable (persists across reboots):**
   ```ini
   [General]
   GreeterEnvironment=SDDM_WEATHER_API_KEY=YOUR_API_KEY_HERE
   ```

3. **Set restrictive permissions (only root can read):**
   ```bash
   sudo chmod 600 /etc/sddm.conf.d/weather.conf
   sudo chown root:root /etc/sddm.conf.d/weather.conf
   ```

4. **Verify it's permanent:**
   ```bash
   ls -la /etc/sddm.conf.d/weather.conf
   # Should show: -rw------- 1 root root
   
   # This file persists across:
   # ✓ System reboots
   # ✓ SDDM restarts
   # ✓ Theme updates
   ```

5. **Configure theme (without API key in file):**
   ```bash
   sudo nano /usr/share/sddm/themes/glassmorphism-dark/theme.conf
   ```
   
   ```ini
   [General]
   WeatherEnabled=true
   # WeatherApiKey not needed - using env variable!
   WeatherLocation=Berlin,DE
   WeatherUnits=metric
   WeatherUpdateInterval=30
   ```

6. **Apply changes (only needed once):**
   ```bash
   sudo systemctl restart sddm
   ```

#### Alternative Methods (Also Persistent)

**System-wide environment variable:**
```bash
# Add to /etc/environment (affects all users and services)
echo "SDDM_WEATHER_API_KEY=YOUR_API_KEY" | sudo tee -a /etc/environment

# Or add to SDDM service file
sudo systemctl edit sddm
# Add:
# [Service]
# Environment="SDDM_WEATHER_API_KEY=YOUR_API_KEY"
```

**Recommendation:** Use `/etc/sddm.conf.d/weather.conf` (Method 2) - it's specific to SDDM and most secure.

### Option B: Config File (Simpler)

1. **Edit theme.conf:**
   ```bash
   sudo nano /usr/share/sddm/themes/glassmorphism-dark/theme.conf
   ```

2. **Add your settings:**
   ```ini
   [General]
   WeatherEnabled=true
   WeatherApiKey=YOUR_API_KEY_HERE
   WeatherLocation=Berlin,DE
   WeatherUnits=metric
   WeatherUpdateInterval=30
   ```

3. **Save and restart SDDM:**
   ```bash
   sudo systemctl restart sddm
   ```

**Priority:** Environment variable takes precedence over config file setting.

## Step 3: Verify

After restarting SDDM, you should see the weather widget in the top right corner with:
- Weather icon (☀️, ☁️, 🌧️, etc.)
- Current temperature
- City name on hover

## Location Formats

**City with country code (recommended):**
```ini
WeatherLocation=Berlin,DE
WeatherLocation=New York,US
WeatherLocation=London,GB
WeatherLocation=Tokyo,JP
```

**City only:**
```ini
WeatherLocation=Paris
WeatherLocation=Sydney
```

**Coordinates (for precision):**
```ini
WeatherLocation=lat=52.52&lon=13.41  # Berlin
```

## Units

**Metric (Celsius, km/h):**
```ini
WeatherUnits=metric
```

**Imperial (Fahrenheit, mph):**
```ini
WeatherUnits=imperial
```

## Update Intervals

How often to fetch new weather data (in minutes):

```ini
WeatherUpdateInterval=15   # Every 15 minutes (4 per hour)
WeatherUpdateInterval=30   # Every 30 minutes (2 per hour) - default
WeatherUpdateInterval=60   # Every hour
```

**Note:** Free API tier allows 60 calls/minute, 1,000,000/month

## Troubleshooting

### Widget Shows "⚠️ No connection"

**Check internet connection:**
```bash
ping -c 3 api.openweathermap.org
```

**Test API key manually:**
```bash
curl "https://api.openweathermap.org/data/2.5/weather?q=London&appid=YOUR_API_KEY&units=metric"
```

**Expected response:**
```json
{
  "weather": [...],
  "main": {"temp": 15.2, ...},
  "name": "London",
  ...
}
```

### Icons Show as Squares/Boxes

This should NOT happen as Font Awesome is bundled with the theme.

**If it does:**
```bash
# Verify font file exists
ls -lh "/usr/share/sddm/themes/glassmorphism-dark/Assets/fonts/Font Awesome 6 Free-Solid-900.otf"

# File should be ~300KB
# If missing, reinstall theme
```

The theme uses QML FontLoader to load the font directly, no system installation needed.

### Widget Not Visible at All

**Check all three required conditions:**

```bash
# 1. Check if enabled
grep "WeatherEnabled" /usr/share/sddm/themes/glassmorphism-dark/theme.conf

# 2. Check if API key is set (environment variable)
sudo cat /etc/sddm.conf.d/weather.conf

# OR check if in config file
grep "WeatherApiKey" /usr/share/sddm/themes/glassmorphism-dark/theme.conf
```

**Both must be present:**
- ✅ WeatherEnabled=true
- ✅ API key set (either method)

**Check SDDM logs for warnings:**
```bash
journalctl -u sddm -b | grep -i weather
```

You should see:
- "Weather Widget: Enabled with location: ..." (if working)
- "Weather Widget: Enabled but no API key found!" (if key missing)
- "Weather Widget: Disabled" (if not enabled)

### Widget Shows "⏳" Forever

- API key might not be activated yet (wait 15 minutes)
- Check SDDM logs: `journalctl -u sddm -b | grep -i weather`
- Verify network access at login screen

### Environment Variable Not Working

**Check if variable is set:**
```bash
# View SDDM environment
sudo cat /etc/sddm.conf.d/weather.conf

# Or check systemd environment
sudo systemctl show sddm | grep Environment
```

**Verify it persists after reboot:**
```bash
# Reboot system
sudo reboot

# After reboot, check if file still exists
ls -la /etc/sddm.conf.d/weather.conf

# Should still be there with your API key
sudo cat /etc/sddm.conf.d/weather.conf
```

**Common issues:**
- File deleted? → Recreate with `./set-weather-key.sh`
- Wrong permissions? → `sudo chmod 600 /etc/sddm.conf.d/weather.conf`
- Typo in variable name? → Must be exactly `SDDM_WEATHER_API_KEY`
- SDDM not reading it? → Restart SDDM: `sudo systemctl restart sddm`

### Wrong Location

**Common mistakes:**
```ini
# Wrong (spaces in name)
WeatherLocation=New York, US

# Correct (no spaces after comma)
WeatherLocation=New York,US

# Wrong (country name)
WeatherLocation=Berlin,Germany

# Correct (2-letter country code)
WeatherLocation=Berlin,DE
```

### API Rate Limits

**Free tier limits:**
- 60 calls per minute
- 1,000,000 calls per month

**With default settings (30 min interval):**
- 2 calls per hour
- ~1,400 calls per month
- Well within limits ✓

### Privacy Concerns

The weather widget:
- ✓ Only sends requests to OpenWeather API
- ✓ Does not track or store any personal data
- ✓ Only transmits: API key + location
- ✓ No telemetry or analytics

**To disable completely:**
```ini
WeatherEnabled=false
```

## API Pricing (Optional)

**Free Tier:**
- ✓ 60 calls/minute
- ✓ 1,000,000 calls/month
- ✓ Current weather data
- ✓ More than enough for SDDM theme

**Paid Tiers:**
Only needed for:
- High-frequency updates
- Forecasts (not used in theme)
- Historical data
- Commercial applications

**Recommendation:** Free tier is perfect for this use case.

## Security Note

**Protect your API key:**

**Best Practice (Environment Variable):**
```bash
# Store key in SDDM environment config
sudo nano /etc/sddm.conf.d/weather.conf

# Set restrictive permissions
sudo chmod 600 /etc/sddm.conf.d/weather.conf
sudo chown root:root /etc/sddm.conf.d/weather.conf

# Now the key is only readable by root
ls -la /etc/sddm.conf.d/weather.conf
# Should be: -rw------- root root
```

**Alternative (Config File):**
```bash
# theme.conf is readable by all users
ls -la /usr/share/sddm/themes/glassmorphism-dark/theme.conf
# -rw-r--r-- root root

# This is acceptable for weather data API keys
# But environment variable method is more secure
```

**Recommendations:**
- ✓ Use environment variable for better security
- ✓ Use dedicated API key only for SDDM
- ✓ Don't use the same key for critical applications
- ✓ Weather data is non-sensitive anyway

## Disable Weather Widget

**Temporary (in config):**
```ini
WeatherEnabled=false
```

**Permanent (remove component):**
```bash
# Comment out in Main.qml
sudo nano /usr/share/sddm/themes/glassmorphism-dark/Main.qml
# Find and comment out WeatherWidget section
```

## Support

For issues:
1. Check this guide
2. Test API manually with curl
3. Check SDDM logs
4. Verify internet connection at login screen

---

**Enjoy your weather-aware login screen! 🌤️**

