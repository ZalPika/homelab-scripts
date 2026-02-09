#!/bin/bash

# File Type Verification Script
# Validates media files by extension and MIME type
# Moves suspicious files to quarantine
# Usage: Run after ClamAV scan completes

DOWNLOAD_DIR="/mnt/quarantine/downloads"
SUSPICIOUS_DIR="/mnt/quarantine/infected"
VERIFIED_DIR="/mnt/quarantine/verified"
LOG_FILE="/var/log/filetype-verify.log"

# Maximum file size for MIME check (500 MB)
MAX_CHECK_SIZE=$((500 * 1024 * 1024))

# Allowed file extensions (case-insensitive)
ALLOWED_EXTENSIONS_REGEX='\.(mkv|mp4|avi|mov|mpg|mpeg|ts|mp3|flac|aac|srt|sub|idx|ass|ssa|vob|ifo|bup|nfo|txt|jpg|jpeg|png)$'

echo "=== File type verification: $(date) ===" >> "$LOG_FILE"

# -----------------------------------------------------------------------------
# STEP 1: Handle DIRECTORIES (complete seasons, albums, etc.)
# -----------------------------------------------------------------------------
find "$DOWNLOAD_DIR" -mindepth 1 -maxdepth 1 -type d -not -name ".incomplete" | while read -r dir; do
    dirname=$(basename "$dir")

    # Check all files inside the directory
    SUSPICIOUS=0
    find "$dir" -type f | while read -r file; do
        filename=$(basename "$file")
        filesize=$(stat -c%s "$file" 2>/dev/null || echo 0)

        # Large files → OK
        if [ "$filesize" -ge "$MAX_CHECK_SIZE" ]; then
            continue
        fi

        # Whitelisted extensions → OK
        if echo "$filename" | grep -Ei "$ALLOWED_EXTENSIONS_REGEX" >/dev/null; then
            continue
        fi

        # MIME check for unknown/small files
        mime_type=$(file --mime-type -b "$file")
        if [[ ! "$mime_type" =~ ^(video|audio|image|text)/.*$ ]]; then
            echo "⚠️  SUSPICIOUS file in directory: $dirname/$filename ($mime_type)" >> "$LOG_FILE"
            SUSPICIOUS=1
            break  # One suspicious file = entire directory is suspicious
        fi
    done

    # Move ENTIRE directory based on result
    if [ "$SUSPICIOUS" -eq 1 ]; then
        echo "🔴 SUSPICIOUS DIRECTORY: $dirname → infected/" >> "$LOG_FILE"
        mv "$dir" "$SUSPICIOUS_DIR/"
    else
        echo "✅ VERIFIED DIRECTORY: $dirname → verified/" >> "$LOG_FILE"
        mv "$dir" "$VERIFIED_DIR/"
    fi
done

# -----------------------------------------------------------------------------
# STEP 2: Handle LOOSE FILES (in root of downloads/)
# -----------------------------------------------------------------------------
find "$DOWNLOAD_DIR" -maxdepth 1 -type f | while read -r file; do
    filename=$(basename "$file")
    filesize=$(stat -c%s "$file" 2>/dev/null || echo 0)

    # Large files → automatically OK
    if [ "$filesize" -ge "$MAX_CHECK_SIZE" ]; then
        echo "✅ OK (large file): $filename" >> "$LOG_FILE"
        mv "$file" "$VERIFIED_DIR/"
        continue
    fi

    # Whitelisted extensions
    if echo "$filename" | grep -Ei "$ALLOWED_EXTENSIONS_REGEX" >/dev/null; then
        echo "✅ OK (whitelist): $filename" >> "$LOG_FILE"
        mv "$file" "$VERIFIED_DIR/"
        continue
    fi

    # MIME check
    mime_type=$(file --mime-type -b "$file")
    if [[ "$mime_type" =~ ^(video|audio|image|text)/.*$ ]]; then
        echo "✅ OK (MIME): $filename ($mime_type)" >> "$LOG_FILE"
        mv "$file" "$VERIFIED_DIR/"
    else
        echo "⚠️  SUSPICIOUS: $filename ($mime_type)" >> "$LOG_FILE"
        mv "$file" "$SUSPICIOUS_DIR/"
    fi
done

echo "=== File type verification completed: $(date) ===" >> "$LOG_FILE"
