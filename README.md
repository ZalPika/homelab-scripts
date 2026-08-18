# homelab-scripts

Shell scripts I use to run my own homelab. Small, specific, and written to solve problems I actually had. Published in case they are useful to someone else, and because I would rather work in the open.

Part of a wider environment documented at [henningbakke.no](https://henningbakke.no).

---

## What's here

```
security/malware-detection/   scan, validate and approve incoming files
backup/proxmox/               host configuration backup with rotation
monitoring/swiftbar/          macOS menu bar status plugin
```

### security/malware-detection

A staged pipeline for files arriving in a watched directory, so nothing reaches shared storage without passing through it.

Files are scanned with ClamAV and quarantined on a hit. Surviving files are checked for mismatches between extension and detected MIME type, which catches the cases a signature scan does not. What is left waits for explicit approval before being moved to its destination.

- `scan-torrents.sh` — ClamAV scan with automatic quarantine
- `verify-filetypes.sh` — extension and MIME type validation
- `approve-and-move.sh` — approval step and destination selection
- `approve-downloads.30s.sh` — status plugin for the menu bar

The approval step is deliberately manual. Automating it would defeat the point of having it.

### backup/proxmox

`backup-proxmox-host.sh` captures the parts of a Proxmox host that are painful to reconstruct from memory: network and storage configuration, cluster settings, user and group files, cron entries, custom scripts and the installed package selection. Compressed with a date stamp, keeping the last four.

Written after I destroyed a host with a mistyped `mv` and discovered how much of the configuration existed only in my head. The full account is in the development log.

### monitoring/swiftbar

`approve-downloads.30s.sh` shows pending file count and pipeline state in the macOS menu bar, with links into the relevant interfaces. Personal convenience rather than infrastructure, but it removes enough friction that the approval step actually gets done.

---

## Requirements

**Server:** Debian or Ubuntu, SSH with key authentication, ClamAV, `file`, `tar`, `rsync`
**Client, for the menu bar plugin only:** macOS with SwiftBar and SSH access

Paths and destinations are set at the top of each script. Read them before running anything.

---

## Notes

These are personal scripts, not a product. They assume my layout, they will not catch everything, and they are not a substitute for network segmentation, patching or backups you have actually tested restoring from. Test somewhere that does not matter first.

No credentials are stored in the scripts. Access is by SSH key throughout.

---

## Where this is going

Host configuration is moving from bash to Ansible roles, verified idempotent against a test environment before they touch anything real. As those replace the scripts here, this repository will shrink rather than grow.

---

## License

MIT. See [LICENSE](LICENSE).

