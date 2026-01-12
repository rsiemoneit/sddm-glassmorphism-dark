# Environment Variable Guide - Persistent Configuration

This guide explains how to set the Weather API key as an environment variable **permanently**.

## Prerequisites

**⚠️ Weather Widget requires BOTH:**

1. ✅ `WeatherEnabled=true` in theme.conf
2. ✅ Valid API key (environment variable OR config file)

**If either is missing → Widget will not be displayed**

## Why Use Environment Variables?

**Security Benefits:**
- ✓ Key stored in root-only readable file (600 permissions)
- ✓ Not visible to regular users
- ✓ Separate from theme configuration
- ✓ Follows security best practices

**Practical Benefits:**
- ✓ Persists across system reboots
- ✓ Survives SDDM restarts
- ✓ Not affected by theme updates
- ✓ Easy to update without editing theme files

## Method 1: Using Helper Script (Recommended)

```bash
cd "/path/to/SDDM Theme"
./scripts/set-weather-key.sh
```

**What the script does:**
1. Prompts for your API key
2. Creates `/etc/sddm.conf.d/weather.conf`
3. Sets permissions to 600 (root only)
4. Enables weather widget if not already enabled

**This is permanent** - you only need to run it once!

## Method 2: Manual Setup (Permanent)

### Step 1: Create Config Directory

```bash
sudo mkdir -p /etc/sddm.conf.d
```

This directory is used by SDDM for additional configuration files.

### Step 2: Create Weather Config File

```bash
sudo nano /etc/sddm.conf.d/weather.conf
```

### Step 3: Add Environment Variable

```ini
[General]
GreeterEnvironment=SDDM_WEATHER_API_KEY=your_api_key_here
```

**Important:**
- Variable name must be exactly `SDDM_WEATHER_API_KEY`
- No quotes around the API key
- No spaces around the `=` sign

### Step 4: Set Secure Permissions

```bash
sudo chmod 600 /etc/sddm.conf.d/weather.conf
sudo chown root:root /etc/sddm.conf.d/weather.conf
```

**Result:**
```bash
ls -la /etc/sddm.conf.d/weather.conf
# -rw------- 1 root root ... weather.conf
```

Only root can read this file!

### Step 5: Restart SDDM

```bash
sudo systemctl restart sddm
```

## Verification

### Check if File Exists

```bash
ls -la /etc/sddm.conf.d/weather.conf
```

Should show: `-rw------- 1 root root`

### View Configuration

```bash
sudo cat /etc/sddm.conf.d/weather.conf
```

Should show your API key.

### Test After Reboot

```bash
sudo reboot
```

After reboot:
```bash
# File should still exist
ls -la /etc/sddm.conf.d/weather.conf

# Configuration should still be there
sudo cat /etc/sddm.conf.d/weather.conf
```

If weather widget shows current weather, it's working!

## Alternative Methods (Also Permanent)

### Option A: System-wide Environment

**File:** `/etc/environment`

```bash
echo "SDDM_WEATHER_API_KEY=your_api_key" | sudo tee -a /etc/environment
```

**Pros:**
- ✓ Available to all services
- ✓ Persistent

**Cons:**
- ✗ Readable by all users
- ✗ Affects entire system

### Option B: SDDM Service Override

```bash
sudo systemctl edit sddm
```

Add:
```ini
[Service]
Environment="SDDM_WEATHER_API_KEY=your_api_key"
```

**Pros:**
- ✓ SDDM-specific
- ✓ Persistent

**Cons:**
- ✗ More complex
- ✗ Can be overwritten by package updates

### Option C: User Environment (NOT Recommended)

```bash
# In ~/.bashrc or ~/.profile
export SDDM_WEATHER_API_KEY=your_api_key
```

**Why NOT recommended:**
- ✗ Only available to your user
- ✗ SDDM runs as different user
- ✗ Won't work for login screen

## Recommendation

**Best Method:** `/etc/sddm.conf.d/weather.conf` (Method 2)

**Reasons:**
1. SDDM-specific (doesn't pollute global environment)
2. Secure (root-only readable)
3. Persistent (survives everything)
4. Official SDDM configuration method
5. Easy to manage

## Updating the API Key

### Method 1: Re-run Helper Script

```bash
./scripts/set-weather-key.sh
```

Overwrites the old key with new one.

### Method 2: Edit Manually

```bash
sudo nano /etc/sddm.conf.d/weather.conf
```

Change the key, save, restart SDDM:
```bash
sudo systemctl restart sddm
```

## Removing the API Key

### Option 1: Delete File

```bash
sudo rm /etc/sddm.conf.d/weather.conf
sudo systemctl restart sddm
```

### Option 2: Disable in Theme

```bash
sudo nano /usr/share/sddm/themes/glassmorphism-dark/theme.conf
```

Change:
```ini
WeatherEnabled=false
```

Key stays in file but won't be used.

## Troubleshooting

### Weather Widget Not Showing

**Check if enabled:**
```bash
grep "WeatherEnabled" /usr/share/sddm/themes/glassmorphism-dark/theme.conf
```

Should show: `WeatherEnabled=true`

**Check if API key is set:**
```bash
sudo cat /etc/sddm.conf.d/weather.conf
```

Should show your key.

### Weather Shows "No connection"

**API key might be wrong:**
```bash
# Test manually
API_KEY=$(sudo grep SDDM_WEATHER_API_KEY /etc/sddm.conf.d/weather.conf | cut -d= -f2)
curl "https://api.openweathermap.org/data/2.5/weather?q=London&appid=$API_KEY"
```

Should return JSON weather data.

### Changes Not Applying

**Restart SDDM:**
```bash
sudo systemctl restart sddm
```

**Check SDDM logs:**
```bash
journalctl -u sddm -b | grep -i weather
```

## Security Notes

### File Permissions

**Correct:**
```bash
-rw------- 1 root root ... weather.conf  # 600
```

**Wrong:**
```bash
-rw-r--r-- 1 root root ... weather.conf  # 644 - readable by all!
```

Fix:
```bash
sudo chmod 600 /etc/sddm.conf.d/weather.conf
```

### Is This Secure Enough?

**For weather API keys: YES**
- Weather data is public information
- API key only accesses weather data
- Rate limits protect against abuse
- Free tier has no cost implications

**For sensitive APIs: Use more security**
- Consider encrypted storage
- Use dedicated API key
- Implement additional access controls

### Backup

**Before system reinstall:**
```bash
sudo cp /etc/sddm.conf.d/weather.conf ~/weather-backup.conf
```

**After reinstall:**
```bash
sudo cp ~/weather-backup.conf /etc/sddm.conf.d/weather.conf
sudo chmod 600 /etc/sddm.conf.d/weather.conf
```

## Summary

**TL;DR:**
1. Run `./set-weather-key.sh` once
2. Key is stored permanently in `/etc/sddm.conf.d/weather.conf`
3. Persists across reboots
4. Only root can read it
5. Done!

---

For more information, see [WEATHER_SETUP.md](WEATHER_SETUP.md)

