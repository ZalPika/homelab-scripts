# Malware-Safe Download Workflow

A comprehensive, multi-layered security system for safely handling downloaded files in a homelab environment. This workflow combines automated scanning, file type verification, and manual approval with GUI integration.

## Overview

This system provides defense-in-depth protection for downloaded media files through three security layers:

1. **ClamAV Malware Scanning** - Detects known malware signatures
2. **File Type Verification** - Validates files by extension and MIME type
3. **Manual Approval** - Human verification before files reach final storage

All suspicious files are automatically quarantined, and the system provides macOS menu bar integration for easy monitoring and approval.

## Architecture

```
┌─────────────────┐
│  qBittorrent    │
│  (Downloads)    │
└────────┬────────┘
         │
         ▼
┌─────────────────────────────────┐
│  /mnt/quarantine/downloads      │  ◄─── Initial landing zone
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│  ClamAV Scan (scan-torrents.sh) │  ◄─── Layer 1: Malware detection
└────────┬────────────────────────┘
         │
         ├─── Infected ──► /mnt/quarantine/infected
         │
         ▼
┌─────────────────────────────────┐
│  File Type Verification         │  ◄─── Layer 2: MIME/extension check
│  (verify-filetypes.sh)          │
└────────┬────────────────────────┘
         │
         ├─── Suspicious ──► /mnt/quarantine/infected
         │
         ▼
┌─────────────────────────────────┐
│  /mnt/quarantine/verified       │  ◄─── Safe files await approval
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│  Manual Approval (macOS GUI)    │  ◄─── Layer 3: Human verification
│  (approve-and-move.sh)          │
└────────┬────────────────────────┘
         │
         ├──► /mnt/media/movies
         ├──► /mnt/media/tvshows
         └──► /mnt/media/downloads
```

## Prerequisites

### Server Side (Linux)
- ClamAV antivirus with updated signatures
- `file` command (MIME type detection)
- SSH server with key-based authentication
- qBittorrent or similar download client

### Client Side (macOS)
- SSH key configured for passwordless access
- SwiftBar (optional, for menu bar integration)
- Network/VPN access to server

## Installation

### 1. Server Setup

```bash
# Install ClamAV
apt-get install clamav clamav-daemon

# Update virus definitions
freshclam

# Create quarantine directories
mkdir -p /mnt/quarantine/{downloads,infected,verified}
chmod 755 /mnt/quarantine/{downloads,infected,verified}

# Create media directories
mkdir -p /mnt/media/{movies,tvshows,downloads}

# Copy scripts to server
scp scan-torrents.sh verify-filetypes.sh user@server:/usr/local/bin/
ssh user@server "chmod +x /usr/local/bin/{scan-torrents,verify-filetypes}.sh"
```

### 2. Configure qBittorrent

Set download completion directory:
```
/mnt/quarantine/downloads
```

Configure "Run external program on torrent completion":
```bash
/usr/local/bin/scan-torrents.sh
```

### 3. Setup Automation

Add to crontab (`crontab -e`):
```cron
# Run file verification 2 minutes after ClamAV scan
*/5 * * * * /usr/local/bin/scan-torrents.sh
*/5 * * * * sleep 120 && /usr/local/bin/verify-filetypes.sh
```

### 4. macOS Client Setup

```bash
# Copy approval script
cp approve-and-move.sh ~/bin/
chmod +x ~/bin/approve-and-move.sh

# Edit configuration
nano ~/bin/approve-and-move.sh
# Update PROXMOX_HOST and PROXMOX_USER

# Optional: Install SwiftBar plugin
cp approve-downloads.30s.sh ~/Library/Application\ Support/SwiftBar/
chmod +x ~/Library/Application\ Support/SwiftBar/approve-downloads.30s.sh
```

### 5. SSH Key Setup

```bash
# Generate SSH key (if not exists)
ssh-keygen -t ed25519 -C "homelab-automation"

# Copy to server
ssh-copy-id user@server-ip

# Test passwordless login
ssh user@server-ip "echo 'Connection successful'"
```

## 📝 Script Documentation

### scan-torrents.sh

**Purpose:** First security layer - malware detection

**Functionality:**
- Scans all files in `/mnt/quarantine/downloads`
- Automatically moves infected files to `/mnt/quarantine/infected`
- Logs all activity to `/var/log/clamav-scan.log`
- Provides exit codes for automation integration

**Usage:**
```bash
./scan-torrents.sh
```

**Exit Codes:**
- `0` - No malware found
- `1` - Malware detected and moved
- `2` - Scan error

**Log Format:**
```
=== Scan started: 2026-02-09 10:00:00 ===
✅ No malware found
=== Scan completed: 2026-02-09 10:00:15 ===
```

---

### verify-filetypes.sh

**Purpose:** Second security layer - file type validation

**Functionality:**
- Validates files by extension whitelist (mkv, mp4, avi, mov, mp3, etc.)
- Performs MIME type checking on small files (<500MB)
- Handles both individual files and complete directories
- Moves verified files to `/mnt/quarantine/verified`
- Quarantines suspicious files to `/mnt/quarantine/infected`

**Logic:**
1. **Large files** (>500MB): Automatically verified (media files are typically large)
2. **Whitelisted extensions**: Verified based on extension
3. **Unknown/small files**: MIME type check required
4. **Directories**: One suspicious file = entire directory quarantined

**Allowed Extensions:**
```
Video: mkv, mp4, avi, mov, mpg, mpeg, ts
Audio: mp3, flac, aac
Subtitles: srt, sub, idx, ass, ssa
DVD: vob, ifo, bup
Other: nfo, txt, jpg, jpeg, png
```

**Usage:**
```bash
./verify-filetypes.sh
```

**Example Log:**
```
=== File type verification: 2026-02-09 10:05:00 ===
✅ VERIFIED DIRECTORY: Season.01 → verified/
✅ OK (large file): movie.mkv
⚠️  SUSPICIOUS: suspicious.exe (application/x-dosexec)
=== File type verification completed: 2026-02-09 10:05:30 ===
```

---

### approve-and-move.sh

**Purpose:** Third security layer - manual approval with GUI

**Functionality:**
- Provides macOS GUI for file selection
- Checks ClamAV logs for recent malware detections
- Allows multi-select file approval
- Destination selection (Movies/TV Shows/Others)
- Displays user-friendly progress and error messages

**Workflow:**
1. Connects to server via SSH
2. Lists files in `/mnt/quarantine/verified`
3. Checks ClamAV logs for recent malware
4. Presents GUI for file selection
5. Prompts for destination directory
6. Moves approved files to final location
7. Shows completion summary

**Usage:**
```bash
./approve-and-move.sh
```

**Dialog Types:**
- ✅ Success: "Done! X file(s) moved to Movies"
- ⚠️ Warning: "Malware detected by ClamAV! Check logs before proceeding"
- ❌ Error: "Cannot connect to server! Check SSH configuration"

**Configuration Variables:**
```bash
PROXMOX_HOST="192.168.1.10"     # Your server IP
PROXMOX_USER="root"              # Your SSH username
MOVIES_DIR="/mnt/media/movies"
TVSHOWS_DIR="/mnt/media/tvshows"
OTHERS_DIR="/mnt/media/downloads"
```

---

### approve-downloads.30s.sh (SwiftBar Plugin)

**Purpose:** macOS menu bar monitoring and quick access

**Functionality:**
- Displays real-time file count and security status
- Shows infected file count if any malware detected
- Provides quick launch for approval script
- Direct links to qBittorrent web UI
- Auto-refreshes every 30 seconds

**Status Indicators:**
- 🟢 OK - No files pending, no malware
- 🟡 X files - Files awaiting approval
- 🔴 X infected - Malware detected
- ⚪ Unknown - Cannot connect to server

**Menu Options:**
- Run approval - Launches approve-and-move.sh
- Open qBittorrent - Opens web interface
- View ClamAV log - Shows recent scan results
- Refresh - Manual status update

**Installation:**
```bash
cp approve-downloads.30s.sh ~/Library/Application\ Support/SwiftBar/
chmod +x ~/Library/Application\ Support/SwiftBar/approve-downloads.30s.sh
```

---

### backup-proxmox-host.sh

**Purpose:** System configuration backup

**Functionality:**
- Backs up critical Proxmox configuration files
- Includes network, storage, and user settings
- Captures cron jobs and custom scripts
- Creates compressed archives with date stamps
- Automatically rotates old backups (keeps last 4)

**Backed Up Files:**
```
Network:    /etc/network/interfaces, /etc/hosts
Storage:    /etc/fstab
Proxmox:    /etc/pve/* (entire Proxmox config)
Security:   /root/.ssh, /etc/passwd, /etc/shadow, /etc/group
Automation: /etc/cron.d, /var/spool/cron/crontabs
Scripts:    /root/*.sh
Packages:   dpkg selections list
```

**Usage:**
```bash
./backup-proxmox-host.sh
```

**Output:**
```
Backup completed: /mnt/backup-disk/configs/proxmox-host/proxmox-host-2026-02-09.tar.gz
```

**Recommended Schedule:**
```cron
# Daily backup at 2 AM
0 2 * * * /root/backup-proxmox-host.sh
```

## 🔒 Security Features

### Defense in Depth
- **Layer 1:** Signature-based malware detection (ClamAV)
- **Layer 2:** File type validation (MIME/extension)
- **Layer 3:** Human verification (manual approval)

### Quarantine System
- Suspicious files never reach media library
- All infected files isolated in separate directory
- Manual review required for all downloads

### Logging
- Comprehensive activity logs for all operations
- Audit trail for security incidents
- Easy troubleshooting with timestamped entries

### Network Security
- SSH key-based authentication only
- Optional VPN for remote access
- No password authentication allowed

## 🛠️ Troubleshooting

### Connection Issues

**Problem:** "Cannot connect to server"
```bash
# Test SSH connection
ssh -v user@server-ip

# Check SSH key
ssh-add -l

# Verify server is reachable
ping server-ip
```

### ClamAV Issues

**Problem:** "Outdated virus definitions"
```bash
# Update definitions
sudo freshclam

# Check update status
sudo freshclam --version
```

### File Permission Issues

**Problem:** "Permission denied when moving files"
```bash
# Fix quarantine permissions
sudo chown -R user:user /mnt/quarantine
sudo chmod -R 755 /mnt/quarantine

# Fix media permissions
sudo chown -R user:user /mnt/media
sudo chmod -R 755 /mnt/media
```

### SwiftBar Not Updating

**Problem:** Menu bar shows stale data
```bash
# Check SSH timeout settings
ssh -o ConnectTimeout=5 user@server-ip "echo OK"

# Verify script permissions
chmod +x ~/Library/Application\ Support/SwiftBar/approve-downloads.30s.sh

# Check SwiftBar logs in Console.app
```

## Monitoring

### Key Metrics to Track

1. **Scan frequency**: How often are scans running?
2. **Detection rate**: How many files are quarantined?
3. **False positives**: Are legitimate files being blocked?
4. **Processing time**: How long until files are available?

### Log Locations

```bash
# ClamAV scan logs
tail -f /var/log/clamav-scan.log

# File verification logs
tail -f /var/log/filetype-verify.log

# System logs
journalctl -u clamav-daemon -f
```

### Health Checks

```bash
# Check ClamAV status
systemctl status clamav-daemon

# Check disk space
df -h /mnt/quarantine

# Count pending files
ls -1 /mnt/quarantine/verified | wc -l

# Count quarantined files
ls -1 /mnt/quarantine/infected | wc -l
```

## Workflow Examples

### Normal Operation

```
1. qBittorrent downloads file → /mnt/quarantine/downloads
2. ClamAV scans (2 minutes) → No malware found
3. verify-filetypes.sh runs → File validated
4. File moved to → /mnt/quarantine/verified
5. SwiftBar shows → "🟡 1 file"
6. User clicks "Run approval"
7. User selects file and destination
8. File moved to → /mnt/media/movies
9. SwiftBar shows → "🟢 OK"
```

### Malware Detection

```
1. qBittorrent downloads file → /mnt/quarantine/downloads
2. ClamAV scans → Malware detected!
3. File moved to → /mnt/quarantine/infected
4. SwiftBar shows → "🔴 1 infected"
5. User reviews ClamAV log
6. User manually deletes infected file
7. SwiftBar shows → "🟢 OK"
```

### Suspicious File Type

```
1. File passes ClamAV scan
2. verify-filetypes.sh detects → suspicious.exe (wrong MIME type)
3. File moved to → /mnt/quarantine/infected
4. User reviews file manually
5. User decides to delete or whitelist
```

## Best Practices

### Automation
- Run scans immediately after download completion
- Schedule regular backup rotations
- Monitor logs for unusual patterns

### Security
- Keep ClamAV definitions updated daily
- Review quarantined files weekly
- Never bypass verification layers

### Maintenance
- Clean old logs monthly
- Review and update extension whitelist
- Test SSH connectivity regularly

### Monitoring
- Check SwiftBar status daily
- Review false positives
- Adjust MIME type rules as needed

## Additional Resources

### ClamAV
- Official documentation: https://docs.clamav.net/
- Signature updates: `freshclam`
- Custom signatures: `/var/lib/clamav/`

### File Type Detection
- MIME types reference: https://www.iana.org/assignments/media-types/
- `file` command manual: `man file`

### SSH Security
- Key-based auth guide: `man ssh-keygen`
- SSH config options: `man ssh_config`

### SwiftBar
- Plugin documentation: https://github.com/swiftbar/SwiftBar
- SF Symbols reference: https://developer.apple.com/sf-symbols/

## Contributing

This system is designed for personal homelab use. Feel free to adapt and modify for your environment.

### Customization Ideas
- Add email notifications for malware detections
- Integrate with Telegram/Discord for alerts
- Add automatic IMDB/TMDB metadata fetching
- Implement automatic subtitle downloads

## 📄 License

These scripts are provided as-is for educational and personal use.

## Disclaimer

No security system is perfect. This workflow significantly reduces risk but cannot guarantee 100% protection. Always:
- Keep all software updated
- Monitor logs regularly
- Use additional security measures (firewalls, VPNs, network segmentation)
- Never execute files from untrusted sources

## Acknowledgments

This workflow was developed through practical homelab experience and represents real-world security practices for safe media downloads in a home network environment.
