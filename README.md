# f5-ucs-backup

A bash script for F5 BIG-IP that creates an encrypted UCS archive, manages retention, checks available disk space, and self-installs a daily cron job on first run.

## Features

- Creates a passphrase-encrypted UCS archive via `tmsh`
- Archives named `<hostname>_<YYYYMMDD_HHMMSS>.ucs` for easy sorting
- Retains the N most recent copies and removes older ones
- Checks `/shared` free space before running and aborts if below threshold
- Reads encryption passphrase from `/config/passph`; creates the file with a default passphrase if it does not exist
- Self-installs a daily 2am cron job on first execution
- Logs all key events (backup created, cron installed, errors, low disk) to syslog via `local0`

## Requirements

- F5 BIG-IP with `tmsh` available
- Bash
- Run as root or a user with `tmsh` access

## Installation

Copy the script to the BIG-IP and make it executable:

```bash
scp f5_ucs_backup.sh root@<bigip>:/shared/scripts/
ssh root@<bigip> "chmod +x /shared/scripts/f5_ucs_backup.sh"
```

## Usage

```bash
bash f5_ucs_backup.sh [copies_to_keep] [min_free_mb]
```

| Parameter       | Description                                          | Default |
|----------------|------------------------------------------------------|---------|
| `copies_to_keep` | Number of recent UCS archives to retain            | `3`     |
| `min_free_mb`    | Minimum free space on `/shared` required to run (MB) | `250`   |

Both parameters are saved to `.ucs_keep` and `.ucs_min_free` alongside the script and reused on subsequent runs if omitted.

**Examples:**

```bash
# Run with defaults (keep 3 copies, require 250MB free)
bash f5_ucs_backup.sh

# Keep 5 copies, require 500MB free — settings are saved for future runs
bash f5_ucs_backup.sh 5 500
```

## First Run

On first execution the script will:

1. Create `/config/passph` with the default passphrase `CallYourShot!` if it does not already exist — **change this immediately**
2. Create `/shared/backup` if it does not exist
3. Install a cron job to run the script daily at 2:00am

## How the Backup Is Made

The script creates the archive with this `tmsh` command:

```bash
tmsh save sys ucs /shared/backup/bigip01_20261204_020001.ucs passphrase "YourPassphrase"
```

To restore an archive on the BIG-IP:

```bash
tmsh load sys ucs /shared/backup/bigip01_20261204_020001.ucs passphrase "YourPassphrase"
```

## Passphrase

The UCS encryption passphrase is read from `/config/passph`. To change it:

```bash
echo "YourNewPassphrase" > /config/passph
chmod 600 /config/passph
```

## Logs

All events are written to syslog with the tag `f5_ucs_backup` and facility `local0`:

```bash
grep f5_ucs_backup /var/log/messages
```

Example entries:

```
Dec  4 02:00:01 bigip01 f5_ucs_backup: UCS backup created successfully: /shared/backup/bigip01_20261204_020001.ucs
Dec  4 02:00:01 bigip01 f5_ucs_backup: Cron job installed: 0 2 * * * /shared/scripts/f5_ucs_backup.sh >> /var/log/ucs_backup.log 2>&1
```

## Cron Log

Script output is logged to `/var/log/ucs_backup.log` once the cron job is installed.

## Author

Christopher Hull &lt;christopherwhull@gmail.com&gt;

## Documentation

Full documentation: https://christopherwhull.github.io/f5-ucs-backup/
