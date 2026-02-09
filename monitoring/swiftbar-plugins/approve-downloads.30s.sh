#!/bin/zsh

# <swiftbar.title>Approve Downloads</swiftbar.title>
# <swiftbar.icon>checkmark.shield</swiftbar.icon>
# <swiftbar.refreshInterval>30</swiftbar.refreshInterval>

# SwiftBar Plugin - Download Approval Status
# Displays file count and security status in macOS menu bar
# Requires: SwiftBar, SSH key authentication to server

PROXMOX="root@192.168.1.10"  # Replace with your server
DOWNLOAD_DIR="/mnt/quarantine/verified"
CLAM_LOG="/var/log/clamav-scan.log"
SCRIPT="$HOME/bin/approve-and-move.sh"

# -----------------------------
# Get file count in downloads
# -----------------------------
FILE_COUNT=$(ssh -o BatchMode=yes -o ConnectTimeout=5 $PROXMOX \
  "ls -1 ${DOWNLOAD_DIR} 2>/dev/null | grep -v '^incomplete$' | wc -l" 2>/dev/null)

if ! [[ "$FILE_COUNT" =~ ^[0-9]+$ ]]; then
  FILE_COUNT="?"
fi

# -----------------------------
# Get infected file count
# -----------------------------
INFECTED_COUNT=$(ssh -o BatchMode=yes -o ConnectTimeout=5 $PROXMOX \
  "ls -1 /mnt/quarantine/infected 2>/dev/null | wc -l" 2>/dev/null)

if ! [[ "$INFECTED_COUNT" =~ ^[0-9]+$ ]]; then
  INFECTED_COUNT=0
fi

# -----------------------------
# Check malware status
# -----------------------------
MALWARE=$(ssh -o BatchMode=yes -o ConnectTimeout=3 $PROXMOX \
  "tail -20 ${CLAM_LOG} 2>/dev/null | grep FOUND" 2>/dev/null)

# -----------------------------
# Menu bar title
# -----------------------------
if [ "$FILE_COUNT" = "?" ]; then
  echo "⚪ Unknown | sfimage=questionmark.circle"
elif [ "$INFECTED_COUNT" -gt 0 ]; then
  echo "🔴 $INFECTED_COUNT infected | sfimage=exclamationmark.shield"
elif [ "$FILE_COUNT" -gt 0 ]; then
  echo "🟡 $FILE_COUNT files | sfimage=tray.and.arrow.down"
else
  echo "🟢 OK | sfimage=checkmark.shield"
fi

echo "---"

# -----------------------------
# Menu options
# -----------------------------
echo "Run approval | bash='$SCRIPT' terminal=false refresh=true sfimage=play.circle"
echo "Open qBittorrent | href=http://downloads.local:8080 sfimage=arrow.up.arrow.down.square"
echo "View ClamAV log | bash='$HOME/bin/show-clamav-log.sh' terminal=true sfimage=doc.text"
echo "---"
echo "Refresh | refresh=true sfimage=arrow.clockwise"
