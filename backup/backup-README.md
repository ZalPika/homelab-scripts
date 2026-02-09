# Backup Scripts

Automated backup solutions for homelab infrastructure with focus on disaster recovery and system migration.

## 📂 Available Scripts

### [Proxmox Host Backup](proxmox/)

Complete configuration backup for Proxmox VE hosts with automatic rotation.

**What's Backed Up:**
- ✅ Network configuration (`/etc/network/interfaces`, `/etc/hosts`)
- ✅ Storage mounts (`/etc/fstab`)
- ✅ Proxmox configuration (`/etc/pve/*`)
- ✅ User data (`/etc/passwd`, `/etc/shadow`, `/etc/group`)
- ✅ SSH keys and authentication (`/root/.ssh`)
- ✅ Cron jobs (`/etc/cron.d`, `/var/spool/cron/crontabs`)
- ✅ Custom scripts (`/root/*.sh`)
- ✅ Package selections (for reinstallation)

**Features:**
- Compressed tar.gz archives
- Date-stamped backups
- Automatic rotation (keeps last 4)
- Easy restoration process
- Minimal downtime

**Script:**
- `backup-proxmox-host.sh` - Complete host configuration backup

**Use Case:** Disaster recovery, system migration, configuration rollback, pre-upgrade safety net.

**[→ Full Documentation](proxmox/README.md)**

---

## 💾 Backup Strategy - The 3-2-1 Rule

These scripts automate backup creation. You need a strategy for storage:

### The 3-2-1 Rule
- **3** copies of your data (original + 2 backups)
- **2** different storage types (local + external/cloud)
- **1** offsite backup (remote location or cloud)

### Example Implementation
```
Original:  Proxmox host running
Backup 1:  Local NAS/external drive (these scripts)
Backup 2:  Cloud storage (rsync/rclone to cloud)
```

### Recommended Backup Frequency

| Data Type | Frequency | Retention |
|-----------|-----------|-----------|
| Host config | Daily | 4 copies |
| LXC containers | Weekly | 4 copies |
| VM snapshots | Before changes | 2 copies |
| Critical data | Hourly | 24 copies |

---

## 🚀 Quick Start

### Prerequisites
- Proxmox VE host (6.x or 7.x)
- External storage mounted (NAS, USB, network share)
- Sufficient disk space (typically <100MB per backup)
- Cron access (for automation)
- Root or sudo access

### Basic Setup

1. **Prepare backup destination**
   ```bash
   # Create backup directory
   mkdir -p /mnt/backup-disk/configs/proxmox-host
   
   # Verify permissions
   chmod 750 /mnt/backup-disk/configs/proxmox-host
   ```

2. **Copy script to host**
   ```bash
   scp backup-proxmox-host.sh root@proxmox-host:/root/
   ssh root@proxmox-host "chmod +x /root/backup-proxmox-host.sh"
   ```

3. **Test manual backup**
   ```bash
   ssh root@proxmox-host "/root/backup-proxmox-host.sh"
   ```

4. **Verify backup created**
   ```bash
   ssh root@proxmox-host "ls -lh /mnt/backup-disk/configs/proxmox-host/"
   ```

5. **Schedule automatic backups**
   ```bash
   ssh root@proxmox-host "crontab -e"
   # Add line:
   0 2 * * * /root/backup-proxmox-host.sh
   ```

---

## 📋 What Gets Backed Up - Details

### Network Configuration
```
/etc/network/interfaces    # Network interfaces and VLANs
/etc/hosts                 # Hostname mappings
/etc/hostname              # System hostname
```
**Why:** Essential for restoring network connectivity after disaster.

### Storage Configuration
```
/etc/fstab                 # Filesystem mount points
/etc/samba/smb.conf        # Samba shares (if configured)
```
**Why:** Restore storage mounts and shares exactly as configured.

### Proxmox Configuration
```
/etc/pve/*                 # Complete Proxmox configuration
                          # Includes VMs, containers, storage, users
```
**Why:** The heart of your Proxmox setup. Essential for recovery.

### Authentication & Security
```
/root/.ssh/                # SSH keys and authorized_keys
/etc/passwd                # User accounts
/etc/shadow                # Encrypted passwords
/etc/group                 # Group memberships
```
**Why:** Maintain access and security settings after restore.

### Automation & Scripts
```
/etc/cron.d/               # System cron jobs
/var/spool/cron/crontabs/  # User cron jobs
/root/*.sh                 # Custom scripts
```
**Why:** Preserve automation and custom tooling.

### Package Information
```
installed-packages.txt     # dpkg package selections
```
**Why:** Reinstall same packages after fresh OS install.

---

## 🔄 Restoration Procedures

### Full System Restore

**Scenario:** Complete Proxmox host failure, fresh OS install

```bash
# 1. Install fresh Proxmox OS
# 2. Mount backup location
mount /dev/sdX /mnt/backup-disk

# 3. Extract latest backup
cd /
tar -xzf /mnt/backup-disk/configs/proxmox-host/proxmox-host-2026-02-09.tar.gz

# 4. Restore configuration files
cp -a 2026-02-09/network/interfaces /etc/network/
cp -a 2026-02-09/fstab /etc/
cp -a 2026-02-09/pve/* /etc/pve/
# ... restore other files as needed

# 5. Restore packages (optional)
dpkg --set-selections < 2026-02-09/installed-packages.txt
apt-get dselect-upgrade

# 6. Reboot
reboot
```

### Partial Restore

**Scenario:** Recover specific configuration

```bash
# Extract specific files only
tar -xzf backup.tar.gz 2026-02-09/network/interfaces
cp 2026-02-09/network/interfaces /etc/network/
```

### Verification After Restore

```bash
# Check network
ip addr show
ping 8.8.8.8

# Check Proxmox services
systemctl status pve-cluster
systemctl status pvedaemon

# Verify VMs/containers
pct list
qm list

# Test web UI
curl -k https://localhost:8006
```

---

## 📊 Backup Size & Performance

### Typical Backup Sizes
| Component | Size (uncompressed) | Size (compressed) |
|-----------|---------------------|-------------------|
| Config files | 5-10 MB | 1-2 MB |
| /etc/pve | 10-50 MB | 2-5 MB |
| Scripts | <1 MB | <500 KB |
| **Total** | **15-60 MB** | **3-8 MB** |

### Performance Impact
- **Backup time:** 10-30 seconds
- **CPU usage:** Low (compression only)
- **I/O impact:** Minimal (sequential read/write)
- **Downtime:** None (online backup)

### Retention Costs
```
4 backups × 5 MB = ~20 MB total
Monthly: 30 backups × 5 MB = ~150 MB
Yearly: 365 backups × 5 MB = ~1.8 GB
```

**Recommendation:** With automatic rotation (4 copies), disk usage stays minimal.

---

## 🔧 Customization Options

### Change Retention Policy

Edit script to keep more/fewer backups:
```bash
# Keep last 7 backups instead of 4
ls -t "$BACKUP_DIR"/proxmox-host-*.tar.gz | tail -n +8 | xargs -r rm
```

### Add Custom Directories

```bash
# Add to script before compression
cp -a /your/custom/directory "$BACKUP_PATH/custom/"
```

### Exclude Sensitive Files

```bash
# Skip shadow file for reduced security risk
# Comment out this line:
# cp -a /etc/shadow "$BACKUP_PATH/"
```

### Change Backup Location

```bash
BACKUP_DIR="/mnt/nas/proxmox-backups"
```

### Add Encryption

```bash
# Encrypt backup with GPG
tar -czf - -C "$BACKUP_DIR" "$DATE" | \
  gpg --symmetric --cipher-algo AES256 > \
  "$BACKUP_DIR/proxmox-host-$DATE.tar.gz.gpg"
```

---

## 🔐 Security Considerations

### Backup Contains Sensitive Data
- ⚠️ SSH private keys
- ⚠️ Password hashes (/etc/shadow)
- ⚠️ Proxmox configuration (may include API tokens)
- ⚠️ Custom scripts (may contain credentials)

### Protection Measures

**1. Secure Storage Location**
```bash
# Restrict permissions
chmod 700 /mnt/backup-disk/configs/proxmox-host
chown root:root /mnt/backup-disk/configs/proxmox-host
```

**2. Encrypt Backups**
```bash
# Use encryption for offsite storage
gpg --symmetric --cipher-algo AES256 backup.tar.gz
```

**3. Secure Transmission**
```bash
# Use SCP/SFTP for remote backups
scp backup.tar.gz user@remote:/secure/path/
```

**4. Access Control**
```bash
# Limit who can read backups
ls -la /mnt/backup-disk/configs/
# Should show: drwx------ root root
```

---

## 📅 Scheduling Recommendations

### Daily Backups (Recommended)
```cron
# Every day at 2 AM
0 2 * * * /root/backup-proxmox-host.sh
```

### Before Maintenance
```bash
# Run manually before upgrades
/root/backup-proxmox-host.sh
apt update && apt upgrade
```

### Multiple Daily Backups
```cron
# Every 6 hours
0 */6 * * * /root/backup-proxmox-host.sh
```

### Weekly Backups
```cron
# Every Sunday at 3 AM
0 3 * * 0 /root/backup-proxmox-host.sh
```

---

## 🧪 Testing & Validation

### Verify Backup Integrity

```bash
# Test archive can be extracted
tar -tzf proxmox-host-2026-02-09.tar.gz > /dev/null
echo $?  # Should output 0

# List contents
tar -tzf proxmox-host-2026-02-09.tar.gz | head -20

# Check file count
tar -tzf proxmox-host-2026-02-09.tar.gz | wc -l
```

### Test Restoration (Non-Destructive)

```bash
# Extract to temporary location
mkdir /tmp/restore-test
tar -xzf backup.tar.gz -C /tmp/restore-test

# Compare with current config
diff /etc/network/interfaces /tmp/restore-test/2026-02-09/network/interfaces

# Cleanup
rm -rf /tmp/restore-test
```

### Automated Verification Script

```bash
#!/bin/bash
LATEST=$(ls -t /mnt/backup-disk/configs/proxmox-host/*.tar.gz | head -1)
tar -tzf "$LATEST" > /dev/null && echo "✅ Backup valid" || echo "❌ Backup corrupted"
```

---

## 🔔 Monitoring & Alerts

### Check Backup Status

```bash
# List all backups
ls -lh /mnt/backup-disk/configs/proxmox-host/

# Check last backup age
find /mnt/backup-disk/configs/proxmox-host/ -name "*.tar.gz" -mtime -1
# Should return files if backup ran in last 24h
```

### Email Notifications

Add to script:
```bash
# At end of script
echo "Backup completed: $BACKUP_DIR/proxmox-host-$DATE.tar.gz" | \
  mail -s "Proxmox Backup Success" admin@yourdomain.com
```

### Log to Syslog

Add to script:
```bash
logger -t proxmox-backup "Backup completed successfully: proxmox-host-$DATE.tar.gz"
```

---

## 🚨 Troubleshooting

### Backup Failed - Disk Full

```bash
# Check disk space
df -h /mnt/backup-disk

# Clean old backups manually
rm /mnt/backup-disk/configs/proxmox-host/proxmox-host-2026-01-*.tar.gz

# Or increase retention in script
```

### Permission Denied Errors

```bash
# Ensure running as root
whoami  # Should output: root

# Fix backup directory permissions
chown -R root:root /mnt/backup-disk/configs/
```

### Mount Point Missing

```bash
# Check if backup drive mounted
mount | grep backup-disk

# Remount if needed
mount /dev/sdX /mnt/backup-disk
```

---

## 📚 Additional Resources

### Proxmox Documentation
- Backup & Restore: https://pve.proxmox.com/wiki/Backup_and_Restore
- Storage: https://pve.proxmox.com/wiki/Storage

### Backup Best Practices
- 3-2-1 backup strategy
- Test restoration procedures
- Encrypt sensitive backups
- Monitor backup health

### Related Tools
- `rsync` - Incremental backups
- `rclone` - Cloud storage sync
- `borg` - Deduplicating backup
- `restic` - Fast, secure backup

---

**For general repository information, see [main README](../README.md).**
