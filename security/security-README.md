# Security Scripts

Collection of security-focused automation scripts for homelab environments.

## 📂 Available Scripts

### [Malware-Safe Download Workflow](malware-detection/)

Multi-layered protection system for safely handling downloaded files.

**Architecture:**
```
Download → ClamAV → File Type Check → Manual Approval → Storage
             ↓           ↓                  ↓
        Quarantine  Quarantine        Final Media
```

**Features:**
- ✅ ClamAV malware scanning with auto-quarantine
- ✅ MIME type and extension validation
- ✅ Manual approval with macOS GUI
- ✅ Real-time monitoring via SwiftBar
- ✅ Comprehensive audit logging

**Scripts Included:**
- `scan-torrents.sh` - ClamAV scanning automation
- `verify-filetypes.sh` - File type validation
- `approve-and-move.sh` - macOS approval GUI
- `approve-downloads.30s.sh` - SwiftBar monitoring plugin

**Use Case:** Safe media downloads for Plex, Jellyfin, or similar services in homelab.

**[→ Full Documentation](malware-detection/README.md)**

---

## 🔒 Security Philosophy

These scripts implement **defense-in-depth** strategy:

1. **Layer 1: Automated Scanning**
   - ClamAV signature-based detection
   - Immediate quarantine of threats
   - Zero-trust approach to downloads

2. **Layer 2: File Validation**
   - MIME type verification
   - Extension whitelist checking
   - Suspicious pattern detection

3. **Layer 3: Manual Approval**
   - Human verification checkpoint
   - Context-aware decisions
   - Final safety gate

**No security system is perfect.** These scripts significantly reduce risk but cannot guarantee 100% protection. Always maintain additional security layers (firewall, VPN, network segmentation).

---

## 🚀 Quick Start

### Prerequisites
- Linux server (Debian/Ubuntu recommended)
- SSH key authentication configured
- ClamAV installed with updated signatures
- Basic bash/shell knowledge

### Installation Steps

1. **Choose a script category**
   ```bash
   cd security/malware-detection
   ```

2. **Read the specific README**
   ```bash
   cat README.md
   ```

3. **Follow installation instructions**
   - Server-side setup (ClamAV, directories, cron)
   - Client-side setup (macOS scripts, SwiftBar)
   - Test connectivity and permissions

4. **Configure for your environment**
   - Update IP addresses
   - Set correct paths
   - Configure SSH keys

5. **Test thoroughly before production**
   - Test malware detection
   - Verify file approval workflow
   - Check monitoring integration

---

## 📋 Common Use Cases

### Media Server Homelab
```
qBittorrent/Transmission → Security Scripts → Plex/Jellyfin
                                ↓
                        Safe Media Library
```

### General Download Protection
```
Any Download Source → Quarantine → Validation → Approval → Storage
                          ↓
                    Infected Files Isolated
```

### Remote Monitoring
```
Server Status → SwiftBar Plugin → macOS Menu Bar
                      ↓
            Real-time Security Status
```

---

## 🛡️ What These Scripts Protect Against

### ✅ Covered Threats
- Known malware signatures (via ClamAV)
- Executable files disguised as media
- Wrong file types in downloads
- Suspicious file patterns
- Batch malware in archives

### ❌ Not Covered (Requires Additional Tools)
- Zero-day exploits (not in ClamAV database)
- Social engineering attacks
- Network-level threats
- Application vulnerabilities
- Insider threats

**Recommendation:** Use alongside firewall rules, VPN, network segmentation, and regular updates.

---

## 📊 Performance Impact

| Component | CPU Usage | Memory | Disk I/O |
|-----------|-----------|--------|----------|
| ClamAV Scan | Low-Medium | ~400MB | Medium |
| File Validation | Very Low | <10MB | Low |
| macOS Scripts | Negligible | <5MB | Negligible |

**Notes:**
- ClamAV scans run asynchronously
- No impact on download speed
- Minimal overhead on system resources

---

## 🔍 Monitoring & Logs

### Log Locations
```
/var/log/clamav-scan.log        # Malware scan results
/var/log/filetype-verify.log    # File validation results
```

### Key Metrics to Track
- Files scanned per day
- Malware detections
- False positive rate
- Approval turnaround time

### Example Log Analysis
```bash
# Count scans today
grep "$(date +%Y-%m-%d)" /var/log/clamav-scan.log | wc -l

# List detected threats
grep "FOUND" /var/log/clamav-scan.log

# Count quarantined files
ls -1 /mnt/quarantine/infected | wc -l
```

---

## 🧪 Testing & Validation

### Test Malware Detection

Use EICAR test file (harmless test virus):
```bash
# Create EICAR test file
echo 'X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*' > eicar.txt

# Move to downloads
mv eicar.txt /mnt/quarantine/downloads/

# Run scan
./scan-torrents.sh

# Verify it's quarantined
ls /mnt/quarantine/infected/
```

### Test File Validation

```bash
# Create suspicious file
echo "malicious content" > test.exe
mv test.exe /mnt/quarantine/downloads/

# Run validation
./verify-filetypes.sh

# Should be moved to infected/
```

---

## 🔧 Customization

### Adjust File Type Whitelist

Edit `verify-filetypes.sh`:
```bash
ALLOWED_EXTENSIONS_REGEX='\.(mkv|mp4|your-extension)$'
```

### Change Quarantine Paths

Update all scripts:
```bash
DOWNLOAD_DIR="/your/custom/path"
INFECTED_DIR="/your/quarantine/path"
```

### Modify Scan Frequency

Edit crontab:
```cron
*/10 * * * *    # Every 10 minutes
0 * * * *       # Every hour
0 0 * * *       # Daily at midnight
```

---

## 🚨 Incident Response

### If Malware is Detected

1. **Review logs immediately**
   ```bash
   tail -50 /var/log/clamav-scan.log
   ```

2. **Verify quarantine**
   ```bash
   ls -lh /mnt/quarantine/infected/
   ```

3. **Investigate source**
   - Which torrent/download?
   - From which tracker?
   - Block source if necessary

4. **Delete infected files**
   ```bash
   rm -rf /mnt/quarantine/infected/*
   ```

5. **Update ClamAV signatures**
   ```bash
   sudo freshclam
   ```

---

## 📚 Additional Resources

### ClamAV
- Documentation: https://docs.clamav.net/
- Signature updates: `freshclam`
- Custom signatures: `/var/lib/clamav/`

### File Type Detection
- MIME types: https://www.iana.org/assignments/media-types/
- `file` command: `man file`

### Security Best Practices
- OWASP guidelines
- NIST cybersecurity framework
- CIS benchmarks

---

## 🤝 Contributing

Found a security issue? Please report it privately via GitHub security advisories.

Suggestions for improvements:
- Open an issue with "Security Enhancement" label
- Describe the problem and proposed solution
- Include examples if possible

---

## ⚠️ Disclaimer

These scripts are provided as-is for educational and personal use. No warranty is provided. The author is not liable for any damages resulting from the use of these scripts.

**Security is a shared responsibility.** Always:
- Keep all software updated
- Monitor logs regularly
- Test in non-production first
- Maintain multiple security layers
- Follow security best practices

---

**For general repository information, see [main README](../README.md).**
