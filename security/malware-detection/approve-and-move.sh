#!/bin/zsh

# =============================================================================
# Malware-Safe File Approval Script (GUI) - DRY Edition
# Provides macOS GUI for approving and moving verified files from remote server
# =============================================================================

# -----------------------------
# Configuration
# -----------------------------
PROXMOX_HOST="192.168.1.10"  # Replace with your server IP
PROXMOX_USER="root"          # Replace with your username

DOWNLOAD_DIR="/mnt/quarantine/verified"
LOG_DIR="/var/log"

MOVIES_DIR="/mnt/media/movies"
TVSHOWS_DIR="/mnt/media/tvshows"
OTHERS_DIR="/mnt/media/downloads"

# -----------------------------
# Helper Functions
# -----------------------------

show_error() {
    osascript -e "display dialog \"$1\" buttons {\"OK\"} default button \"OK\" with icon stop"
    exit 1
}

show_info() {
    osascript -e "display dialog \"$1\" buttons {\"OK\"} default button \"OK\" with icon note"
}

check_ssh() {
    ssh -o BatchMode=yes -o ConnectTimeout=5 ${PROXMOX_USER}@${PROXMOX_HOST} "echo OK" >/dev/null 2>&1 \
        || show_error "Cannot connect to server!\n\nCheck:\n• Server running\n• SSH key configured\n• Network/VPN connection"
}

get_files() {
    ssh ${PROXMOX_USER}@${PROXMOX_HOST} \
        "ls -1 ${DOWNLOAD_DIR} 2>/dev/null | grep -v '^incomplete$'"
}

check_clamav() {
    SCAN_LOG=$(ssh ${PROXMOX_USER}@${PROXMOX_HOST} \
        "tail -20 ${LOG_DIR}/clamav-scan.log 2>/dev/null | grep -E '(FOUND|Infected files|malware)' | tail -5")

    if echo "$SCAN_LOG" | grep -q "FOUND"; then
        osascript -e 'display dialog "⚠️ Malware detected by ClamAV!\n\nCheck logs before proceeding." buttons {"Cancel", "Continue"} default button "Cancel" with icon caution'
        [ $? -ne 0 ] && exit 1
    fi
}

choose_files() {
    local files_array
    files_array=$(echo "$1" | sed 's/^/"/;s/$/"/' | paste -sd ',' -)

    osascript <<EOF
set fileList to {${files_array}}
set selectedFiles to choose from list fileList with prompt "Select SAFE files:" with multiple selections allowed with title "Approve Downloads"
if selectedFiles is false then
    return ""
else
    return selectedFiles as text
end if
EOF
}

choose_destination() {
    osascript <<EOF
set destList to {"Movies", "TV Shows", "Others"}
set choice to choose from list destList with prompt "Where should the files be stored?" with title "Select Destination"
if choice is false then
    return ""
else
    return item 1 of choice
end if
EOF
}

resolve_destination() {
    case "$1" in
        "Movies")   echo "$MOVIES_DIR|Movies" ;;
        "TV Shows") echo "$TVSHOWS_DIR|TV Shows" ;;
        "Others")   echo "$OTHERS_DIR|Others" ;;
        *) exit 0 ;;
    esac
}

move_files() {
    local selected="$1"
    local dest_dir="$2"
    local dest_name="$3"

    echo "$selected" | while IFS= read -r file; do
        [ -z "$file" ] && continue

        ssh ${PROXMOX_USER}@${PROXMOX_HOST} \
            "mv '${DOWNLOAD_DIR}/${file}' '${dest_dir}/${file}'" \
            && echo "✅ $file → $dest_name" \
            || ERROR=1
    done
}

# -----------------------------
# Main
# -----------------------------

check_ssh

FILES=$(get_files)
[ -z "$FILES" ] && show_info "No files in quarantine/downloads."

check_clamav

SELECTED=$(choose_files "$FILES")
[ -z "$SELECTED" ] && exit 0

DEST_CHOICE=$(choose_destination)
[ -z "$DEST_CHOICE" ] && exit 0
DEST_INFO=$(resolve_destination "$DEST_CHOICE")

DEST_DIR="${DEST_INFO%%|*}"
DEST_NAME="${DEST_INFO##*|}"

move_files "$SELECTED" "$DEST_DIR" "$DEST_NAME"

if [ -z "$ERROR" ]; then
    COUNT=$(echo "$SELECTED" | tr ',' '\n' | wc -l | xargs)
    show_info "✅ Done!\n\n${COUNT} file(s) moved to ${DEST_NAME}"
else
    show_error "⚠️ Some files could not be moved.\n\nCheck Terminal output."
fi

exit 0
