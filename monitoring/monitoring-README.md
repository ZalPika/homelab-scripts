# Monitoring Scripts

Real-time visibility into homelab services and systems through macOS menu bar integration.

## 📂 Available Scripts

### [SwiftBar Plugins](swiftbar/)

macOS menu bar plugins for monitoring remote homelab infrastructure.

**Features:**
- ✅ Real-time status indicators with emoji (🟢🟡🔴⚪)
- ✅ Quick action shortcuts from menu bar
- ✅ Auto-refresh capabilities (configurable interval)
- ✅ Visual alerts for critical states
- ✅ Direct links to web interfaces
- ✅ Minimal resource usage

**Available Plugins:**
- `approve-downloads.30s.sh` - Download approval status and quick actions
  - Shows file count awaiting approval
  - Displays infected file count
  - Quick launch for approval GUI
  - Link to qBittorrent web UI
  - ClamAV log viewer

**Script Naming:** The `.30s.sh` suffix tells SwiftBar to refresh every 30 seconds.

**Use Case:** Monitor download security status, server health, and service availability without opening terminal.

**[→ Full Documentation](swiftbar/README.md)**

---

## 📊 Monitoring Philosophy

Good monitoring should be:

### 🎯 Visible
Information at a glance without requiring actions
- Status indicators in menu bar
- Color-coded alerts
- Contextual information on hover

### ⚡ Actionable
Quick access to common actions
- One-click script execution
- Direct links to web UIs
- Integrated log viewing

### 🔄 Reliable
Consistent updates without manual intervention
- Automatic refresh intervals
- Connection error handling
- Graceful degradation

### 🪶 Non-intrusive
Minimal resource usage and visual noise
- Lightweight SSH queries
- Efficient data fetching
- Subtle notifications

---

## 🚀 Quick Start

### Prerequisites

**macOS Side:**
- macOS 11 (Big Sur) or later
- SwiftBar installed
- SSH key configured for passwordless access
- Network/VPN access to homelab server

**Server Side:**
- SSH server running
- Services to monitor configured
- Log files accessible

### Installation Steps

1. **Install SwiftBar**
   ```bash
   brew install swiftbar
   # Or download from: https://github.com/swiftbar/SwiftBar
   ```

2. **Configure SwiftBar directory**
   ```bash
   # SwiftBar will ask on first launch
   # Default: ~/Library/Application Support/SwiftBar/
   mkdir -p ~/Library/Application\ Support/SwiftBar/
   ```

3. **Copy plugin**
   ```bash
   cp approve-downloads.30s.sh ~/Library/Application\ Support/SwiftBar/
   chmod +x ~/Library/Application\ Support/SwiftBar/approve-downloads.30s.sh
   ```

4. **Configure server connection**
   ```bash
   # Edit plugin file
   nano ~/Library/Application\ Support/SwiftBar/approve-downloads.30s.sh
   
   # Update these lines:
   PROXMOX="root@192.168.1.10"  # Your server IP
   SCRIPT="$HOME/bin/approve-and-move.sh"  # Path to your script
   ```

5. **Refresh SwiftBar**
   - Click SwiftBar icon in menu bar
   - Select "Refresh All"
   - Your plugin should appear

---

## 🎨 Status Indicators Explained

### Download Approval Plugin

**Menu Bar Display:**
```
🟢 OK              # No files pending, no issues
🟡 3 files         # 3 files awaiting approval
🔴 2 infected      # 2 files quarantined as malware
⚪ Unknown         # Cannot connect to server
```

**Dropdown Menu:**
```
Run approval          # Launch GUI approval script
Open qBittorrent      # Direct link to web UI
View ClamAV log       # Show recent scan results
---
Refresh               # Manual refresh
```

### Understanding Icons

| Icon | Meaning | Action Required |
|------|---------|-----------------|
| 🟢 | All clear | None |
| 🟡 | Files pending | Review and approve |
| 🔴 | Security alert | Check infected files |
| ⚪ | Connection issue | Verify network/SSH |

---

## 📋 Configuration Options

### Change Refresh Interval

Rename file to change interval:
```bash
# Every 10 seconds
mv approve-downloads.30s.sh approve-downloads.10s.sh

# Every minute
mv approve-downloads.30s.sh approve-downloads.1m.sh

# Every hour
mv approve-downloads.30s.sh approve-downloads.1h.sh

# Manual only (no auto-refresh)
mv approve-downloads.30s.sh approve-downloads.sh
```

### Customize Menu Options

Edit plugin file to add/remove menu items:
```bash
echo "Custom Action | bash='$HOME/bin/custom-script.sh' terminal=false"
echo "External Link | href=https://example.com"
echo "Run in Terminal | bash='/path/to/script.sh' terminal=true"
```

### Add Visual Styling

SwiftBar supports SF Symbols and formatting:
```bash
echo "Menu Item | sfimage=star.fill color=yellow"
echo "Separator | ---"
echo "Bold Text | font=bold"
echo "Small Text | size=10"
```

---

## 🔧 Creating Custom Plugins

### Basic Template

```bash
#!/bin/zsh

# <swiftbar.title>My Plugin</swiftbar.title>
# <swiftbar.icon>icon.name</swiftbar.icon>
# <swiftbar.refreshInterval>30</swiftbar.refreshInterval>

# Fetch data
DATA=$(ssh user@server "command")

# Menu bar title
echo "Status: $DATA | sfimage=checkmark.circle"

echo "---"

# Menu items
echo "Action 1 | bash='/path/to/action.sh' terminal=false"
echo "Open Link | href=https://example.com"
```

### SSH Best Practices

```bash
# Use connection timeout
ssh -o ConnectTimeout=5 user@server "command"

# Handle connection failures gracefully
RESULT=$(ssh user@server "command" 2>/dev/null)
if [ $? -ne 0 ]; then
    echo "⚪ Error | sfimage=exclamationmark.circle"
    exit 0
fi
```

### Error Handling

```bash
# Check for empty results
if [ -z "$FILE_COUNT" ]; then
    FILE_COUNT="?"
fi

# Validate numeric values
if ! [[ "$COUNT" =~ ^[0-9]+$ ]]; then
    COUNT="?"
fi
```

---

## 📊 Performance & Resource Usage

### Typical Resource Usage

| Metric | Per Plugin | 10 Plugins |
|--------|------------|------------|
| Memory | <5 MB | ~50 MB |
| CPU (idle) | <0.1% | <1% |
| CPU (refresh) | <2% | <10% |
| Network | <1 KB/refresh | <10 KB/refresh |

### Optimization Tips

1. **Use efficient SSH commands**
   ```bash
   # Good: Single SSH call
   ssh server "cmd1; cmd2; cmd3"
   
   # Bad: Multiple SSH calls
   ssh server "cmd1"
   ssh server "cmd2"
   ssh server "cmd3"
   ```

2. **Cache results when possible**
   ```bash
   # Cache file counts for 60 seconds
   CACHE_FILE="/tmp/file_count_cache"
   if [ -f "$CACHE_FILE" ] && [ $(($(date +%s) - $(stat -f%m "$CACHE_FILE"))) -lt 60 ]; then
       FILE_COUNT=$(cat "$CACHE_FILE")
   else
       FILE_COUNT=$(ssh server "ls | wc -l")
       echo "$FILE_COUNT" > "$CACHE_FILE"
   fi
   ```

3. **Set appropriate refresh intervals**
   - Critical monitoring: 10-30 seconds
   - Normal monitoring: 1-5 minutes
   - Background info: 15-60 minutes

---

## 🎯 Common Use Cases

### Server Health Monitoring
```bash
# Check server uptime
UPTIME=$(ssh server "uptime -p")
echo "Uptime: $UPTIME"

# Check disk space
DISK=$(ssh server "df -h / | tail -1 | awk '{print \$5}'")
echo "Disk: $DISK used"

# Check memory
MEM=$(ssh server "free -h | grep Mem | awk '{print \$3\"/\"\$2}'")
echo "Memory: $MEM"
```

### Service Status
```bash
# Check if service is running
if ssh server "systemctl is-active nginx" >/dev/null 2>&1; then
    echo "🟢 Nginx Running"
else
    echo "🔴 Nginx Down"
fi
```

### Log Monitoring
```bash
# Count errors in last hour
ERRORS=$(ssh server "journalctl -u service --since '1 hour ago' | grep ERROR | wc -l")
if [ "$ERRORS" -gt 0 ]; then
    echo "⚠️ $ERRORS errors"
fi
```

---

## 🔔 Notifications & Alerts

### macOS Notifications

Add to plugin:
```bash
# Send notification on error
if [ "$INFECTED_COUNT" -gt 0 ]; then
    osascript -e "display notification \"$INFECTED_COUNT infected files found!\" with title \"Security Alert\""
fi
```

### Sound Alerts

```bash
# Play system sound
afplay /System/Library/Sounds/Glass.aiff
```

### Badge Count

```bash
# Show badge on SwiftBar icon
if [ "$FILE_COUNT" -gt 0 ]; then
    echo "🔴 | badge=$FILE_COUNT"
fi
```

---

## 🧪 Testing & Debugging

### Test Plugin Manually

```bash
# Run plugin directly
~/Library/Application\ Support/SwiftBar/approve-downloads.30s.sh

# Should output menu bar format
```

### Debug SSH Issues

```bash
# Test SSH connection
ssh -v user@server "echo test"

# Check SSH config
cat ~/.ssh/config

# Verify key authentication
ssh-add -l
```

### SwiftBar Debugging

```bash
# Check SwiftBar logs
log show --predicate 'process == "SwiftBar"' --last 5m

# View plugin output
# SwiftBar → Preferences → Plugin → View Output
```

---

## 📚 Advanced Features

### Dynamic Menus

```bash
# Generate menu items from data
ssh server "ls /path/" | while read file; do
    echo "Open $file | bash='open /path/$file'"
done
```

### Nested Submenus

```bash
echo "Main Item"
echo "--Submenu Item 1"
echo "--Submenu Item 2"
echo "----Nested Item"
```

### Keyboard Shortcuts

```bash
echo "Quick Action | shortcut=cmd+shift+a"
```

### Custom Icons

```bash
# Use SF Symbols
echo "Item | sfimage=folder.fill color=blue"

# Use emoji
echo "📁 Files"

# Use custom image
echo "Item | image=base64encodedimage"
```

---

## 🔒 Security Considerations

### SSH Key Security
- ✅ Use dedicated SSH key for automation
- ✅ Restrict key permissions (chmod 600)
- ✅ Consider using SSH agent with timeout
- ❌ Never store passwords in plugins

### Script Permissions
```bash
# Plugin files should be executable only by user
chmod 700 ~/Library/Application\ Support/SwiftBar/*.sh
```

### Sensitive Data
```bash
# Don't display passwords or secrets
# Don't log sensitive information
# Use environment variables for secrets
```

---

## 🤝 Plugin Ideas

### Ideas for Custom Plugins

1. **Container Status** - Monitor Docker/LXC containers
2. **Backup Status** - Check last backup time
3. **Network Traffic** - Show bandwidth usage
4. **Temperature** - Monitor server temperatures
5. **Certificate Expiry** - Alert on SSL cert expiration
6. **Service Uptime** - Track critical service availability
7. **Update Checker** - Show available system updates

---

## 📖 SwiftBar Resources

### Official Documentation
- GitHub: https://github.com/swiftbar/SwiftBar
- Plugin Repository: https://github.com/swiftbar/SwiftBar-Plugins
- SF Symbols: https://developer.apple.com/sf-symbols/

### Example Plugins
Browse community plugins for inspiration:
- System monitoring
- API integrations
- Productivity tools
- Weather, stocks, crypto

---

**For general repository information, see [main README](../README.md).**
