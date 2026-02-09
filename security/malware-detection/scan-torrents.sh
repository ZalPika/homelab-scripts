#!/bin/bash

# Malware Scanning for Downloaded Files
# Scans quarantine directory with ClamAV and moves infected files
# Usage: Run via cron after downloads complete

DOWNLOAD_DIR="/mnt/quarantine/downloads"
INFECTED_DIR="/mnt/quarantine/infected"
LOG_FILE="/var/log/clamav-scan.log"

echo "=== Scan started: $(date) ===" >> "$LOG_FILE"

# Scan all files in downloads directory
clamscan -r -i --move="$INFECTED_DIR" "$DOWNLOAD_DIR" >> "$LOG_FILE" 2>&1

SCAN_EXIT=$?

if [ $SCAN_EXIT -eq 0 ]; then
    echo "✅ No malware found" >> "$LOG_FILE"
elif [ $SCAN_EXIT -eq 1 ]; then
    echo "⚠️  WARNING: Malware found and moved!" >> "$LOG_FILE"
else
    echo "❌ Error during scanning" >> "$LOG_FILE"
fi

echo "=== Scan completed: $(date) ===" >> "$LOG_FILE"
