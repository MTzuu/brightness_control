# External Monitor Brightness Control

Command-line tool to control the brightness of external monitors using DDC/CI protocol.

## Features

- 📟 **Controls ALL external monitors simultaneously**
- ⚡ Parallel brightness changes for fast response
- 🔧 Simple command-line interface
- 🎯 Auto-detects all connected external monitors
- 📊 Get/set brightness with simple commands

## Requirements

- `ddcutil` - DDC/CI communication tool
- External monitor(s) with DDC/CI support

## Installation

### 1. Install ddcutil

#### Arch Linux
```bash
sudo pacman -S ddcutil
```

#### Ubuntu/Debian
```bash
sudo apt install ddcutil
```

#### Fedora
```bash
sudo dnf install ddcutil
```

### 2. Set up permissions

Add your user to the `i2c` group for non-root access:

```bash
sudo usermod -aG i2c $USER
```

Load the i2c-dev kernel module:

```bash
sudo modprobe i2c-dev
echo "i2c-dev" | sudo tee /etc/modules-load.d/i2c-dev.conf
```

**Reboot or log out and back in for group changes to take effect.**

### 3. Verify ddcutil works

```bash
# Detect monitors
ddcutil detect

# Check brightness of first external monitor
ddcutil getvcp 10
```

### 4. Install the script

#### Option A: Build and install from PKGBUILD (Arch Linux)

```bash
cd /home/matze/src/brightness_control
makepkg -si
```

This installs the `brightness` command to `/usr/bin/`.

#### Option B: Install manually

```bash
sudo cp brightness.sh /usr/bin/brightness
sudo chmod +x /usr/bin/brightness
```

#### Option C: Run directly from source

```bash
./brightness.sh get
./brightness.sh set 75
```

## Usage

```bash
# Get current brightness
brightness get

# Set brightness to specific value (0-100)
brightness set 75

# Increase brightness by 5% (default)
brightness up

# Increase brightness by 10%
brightness up 10

# Decrease brightness by 5% (default)
brightness down

# Decrease brightness by 10%
brightness down 10
```

## Multiple Monitors

All connected external monitors are automatically controlled together. When you adjust brightness, all monitors change simultaneously.

### How it works:

- The script auto-detects all displays using `ddcutil detect`
- Brightness changes are applied to all monitors in parallel
- The i3blocks bar shows the brightness level (all monitors stay in sync)

### Verify your monitors:

```bash
ddcutil detect
```

This will show all detected displays:
```
Display 1
   I2C bus:  /dev/i2c-3
   ...
Display 2
   I2C bus:  /dev/i2c-5
   ...
```

### Why unified control?

Most users want consistent brightness across all monitors. This approach:
- **Simplifies usage** - one control for all monitors
- **Faster response** - parallel updates instead of sequential
- **Better UX** - no need to manage multiple blocks or switches

If you need independent control of specific monitors, you can modify the `brightness.sh` script to filter specific display numbers.

## Troubleshooting

### "Permission denied" errors

Make sure you're in the `i2c` group and have loaded the `i2c-dev` module:
```bash
groups  # Should show i2c
lsmod | grep i2c_dev  # Should show the module
```

### Monitor not detected

Some monitors need DDC/CI enabled in their OSD menu. Check your monitor's settings.

### Slow response

First brightness change might be slow (~1 second) due to DDC/CI negotiation. Subsequent changes are faster.

### Command returns nothing

- Check if `ddcutil` works: `ddcutil getvcp 10`
- Ensure the script is executable: `chmod +x brightness.sh`
- Verify monitors are detected: `ddcutil detect`

## Integration Examples

### i3 Keybindings

Add to your `~/.config/i3/config`:

```ini
# External monitor brightness control
bindsym XF86MonBrightnessUp exec --no-startup-id brightness up 5
bindsym XF86MonBrightnessDown exec --no-startup-id brightness down 5
```

### i3blocks / Polybar / Waybar

You can create a blocklet or module that calls this script. For a ready-to-use i3blocks implementation, see the separate i3blocks-brightness repository.

### Shell Aliases

Add to your `.zshrc` or `.bashrc`:

```bash
alias bl='brightness get'
alias blu='brightness up'
alias bld='brightness down'
```

## License

MIT License - Feel free to use and modify as needed.

## Credits

Uses `ddcutil` by Sanford Rockowitz for DDC/CI communication.
