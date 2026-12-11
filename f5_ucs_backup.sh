#!/bin/bash
#
# f5_ucs_backup.sh
#
# Description : Creates an encrypted UCS archive on an F5 BIG-IP, stores it in
#               /shared/backup, and retains only the 3 most recent copies.
#               Checks for adequate free space before running, reads the
#               encryption passphrase from /config/passph (creating it with a
#               default value if absent), and self-installs a daily cron job on
#               first execution.
#
# Author      : Christopher Hull <christopherwhull@gmail.com>
# Created     : 2026-12-04
# Version     : 1.0
#
# Usage       : bash f5_ucs_backup.sh [copies_to_keep] [min_free_mb]
#               copies_to_keep  Number of recent UCS archives to retain (default: 3)
#               min_free_mb     Minimum free space on /shared in MB required to run (default: 250)
#               Both parameters are saved and reused on subsequent runs if omitted.
#               Runs unattended via cron once installed.
#

BACKUP_DIR="/shared/backup"
PASSPHRASE_FILE="/config/passph"
SCRIPT_DIR=$(dirname "$(realpath "$0")")
KEEP_FILE="${SCRIPT_DIR}/.ucs_keep"
MIN_FREE_FILE="${SCRIPT_DIR}/.ucs_min_free"

if [[ -n "$1" ]]; then
    KEEP="$1"
elif [[ -f "$KEEP_FILE" ]]; then
    KEEP=$(cat "$KEEP_FILE")
else
    KEEP=3
fi

if [[ -n "$2" ]]; then
    MIN_FREE_MB="$2"
elif [[ -f "$MIN_FREE_FILE" ]]; then
    MIN_FREE_MB=$(cat "$MIN_FREE_FILE")
else
    MIN_FREE_MB=250
fi

if ! [[ "$KEEP" =~ ^[0-9]+$ ]] || [[ "$KEEP" -lt 1 ]]; then
    echo "ERROR: copies_to_keep must be a whole number of 1 or more (got '${KEEP}')." >&2
    logger -p local0.error -t f5_ucs_backup "Backup aborted: invalid copies_to_keep '${KEEP}'"
    exit 1
fi

if ! [[ "$MIN_FREE_MB" =~ ^[0-9]+$ ]]; then
    echo "ERROR: min_free_mb must be a whole number (got '${MIN_FREE_MB}')." >&2
    logger -p local0.error -t f5_ucs_backup "Backup aborted: invalid min_free_mb '${MIN_FREE_MB}'"
    exit 1
fi

[[ -n "$1" ]] && echo "$KEEP" > "$KEEP_FILE"
[[ -n "$2" ]] && echo "$MIN_FREE_MB" > "$MIN_FREE_FILE"
HOSTNAME=$(tmsh list sys global-settings hostname 2>/dev/null | awk '/hostname/ {print $2}' | cut -d. -f1)
[[ -z "$HOSTNAME" ]] && HOSTNAME=$(/bin/hostname -s 2>/dev/null)
[[ -z "$HOSTNAME" ]] && HOSTNAME=$(uname -n | cut -d. -f1)
if [[ -z "$HOSTNAME" ]]; then
    echo "ERROR: Could not determine hostname." >&2
    logger -p local0.error -t f5_ucs_backup "Backup aborted: hostname could not be determined"
    exit 1
fi
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
UCS_NAME="${HOSTNAME}_${TIMESTAMP}.ucs"

if [[ ! -f "$PASSPHRASE_FILE" ]]; then
    echo "Passphrase file not found. Creating with default passphrase."
    echo "CallYourShot!" > "$PASSPHRASE_FILE"
    chmod 600 "$PASSPHRASE_FILE"
    logger -p local0.warning -t f5_ucs_backup "Passphrase file created with default value at ${PASSPHRASE_FILE} — change it immediately"
fi

PASSPHRASE=$(cat "$PASSPHRASE_FILE")

if [[ -z "$PASSPHRASE" ]]; then
    echo "ERROR: Passphrase file is empty." >&2
    exit 1
fi

mkdir -p "$BACKUP_DIR"

FREE_MB=$(df -m /shared | awk 'NR==2 {print $4}')
if [[ "$FREE_MB" -lt "$MIN_FREE_MB" ]]; then
    echo "ERROR: Less than ${MIN_FREE_MB}MB free on /shared (${FREE_MB}MB available). Aborting backup." >&2
    logger -p local0.warning -t f5_ucs_backup "Backup aborted: insufficient space on /shared (${FREE_MB}MB free, ${MIN_FREE_MB}MB required)"
    exit 1
fi

echo "Creating UCS archive: ${UCS_NAME}"
tmsh save sys ucs "${BACKUP_DIR}/${UCS_NAME}" passphrase "${PASSPHRASE}"

if [[ $? -ne 0 ]]; then
    echo "ERROR: UCS creation failed." >&2
    exit 1
fi

echo "UCS archive created successfully."
logger -p local0.info -t f5_ucs_backup "UCS backup created successfully: ${BACKUP_DIR}/${UCS_NAME}"

# Remove all but the $KEEP most recent .ucs files
mapfile -t OLD_FILES < <(ls -1t "${BACKUP_DIR}/${HOSTNAME}_"*.ucs 2>/dev/null | tail -n +$((KEEP + 1)))

if [[ ${#OLD_FILES[@]} -gt 0 ]]; then
    echo "Removing ${#OLD_FILES[@]} old archive(s):"
    for f in "${OLD_FILES[@]}"; do
        echo "  Deleting: $f"
        rm -f "$f"
    done
else
    echo "No old archives to remove (${KEEP} or fewer copies present)."
fi

echo "Backup complete. Current archives:"
ls -lh "${BACKUP_DIR}/${HOSTNAME}_"*.ucs 2>/dev/null

# Install cron job if not already present
SCRIPT_PATH=$(realpath "$0")
CRON_SCHEDULE="0 2 * * *"
CRON_ENTRY="${CRON_SCHEDULE} ${SCRIPT_PATH} >> /var/log/ucs_backup.log 2>&1"

if ! crontab -l 2>/dev/null | grep -qF "$SCRIPT_PATH"; then
    echo "No cron job found for this script. Installing to run daily at 2am."
    ( crontab -l 2>/dev/null; echo "$CRON_ENTRY" ) | crontab -
    if crontab -l 2>/dev/null | grep -qF "$SCRIPT_PATH"; then
        logger -p local0.info -t f5_ucs_backup "Cron job installed and verified: ${CRON_ENTRY}"
        echo "Cron job installed and verified: ${CRON_ENTRY}"
    else
        logger -p local0.error -t f5_ucs_backup "Cron job installation FAILED — entry not found after insert"
        echo "ERROR: Cron job installation failed — entry not found after insert." >&2
        exit 1
    fi
else
    echo "Cron job already exists. No changes made."
fi
