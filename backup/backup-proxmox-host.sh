#!/bin/bash

# Proxmox Host Backup Script
# Backs up critical configuration files and system settings
# Usage: Run manually or via cron for automated backups

BACKUP_DIR="/mnt/backup-disk/configs/proxmox-host"
DATE=$(date +%Y-%m-%d)
BACKUP_PATH="$BACKUP_DIR/$DATE"

mkdir -p "$BACKUP_PATH"

# Critical configuration files
cp -a /etc/network/interfaces "$BACKUP_PATH/"
cp -a /etc/fstab "$BACKUP_PATH/"
cp -a /etc/hosts "$BACKUP_PATH/"
cp -a /etc/hostname "$BACKUP_PATH/"
cp -a /etc/samba/smb.conf "$BACKUP_PATH/" 2>/dev/null

# Proxmox-specific configuration
cp -a /etc/pve "$BACKUP_PATH/pve/"

# SSH and user data
cp -a /root/.ssh "$BACKUP_PATH/ssh/" 2>/dev/null
cp -a /etc/passwd "$BACKUP_PATH/"
cp -a /etc/shadow "$BACKUP_PATH/"
cp -a /etc/group "$BACKUP_PATH/"

# Cron jobs
cp -a /etc/cron.d "$BACKUP_PATH/cron.d/" 2>/dev/null
cp -a /var/spool/cron/crontabs "$BACKUP_PATH/crontabs/" 2>/dev/null

# Custom scripts
cp -a /root/*.sh "$BACKUP_PATH/scripts/" 2>/dev/null

# Package list (for reinstallation)
dpkg --get-selections > "$BACKUP_PATH/installed-packages.txt"

# Compress backup
tar -czf "$BACKUP_DIR/proxmox-host-$DATE.tar.gz" -C "$BACKUP_DIR" "$DATE"
rm -rf "$BACKUP_PATH"

# Keep only last 4 backups
ls -t "$BACKUP_DIR"/proxmox-host-*.tar.gz | tail -n +5 | xargs -r rm

echo "Backup completed: $BACKUP_DIR/proxmox-host-$DATE.tar.gz"
