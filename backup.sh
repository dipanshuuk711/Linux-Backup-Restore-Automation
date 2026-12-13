#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$HOME/backup-project"
BACKUP_DIR="$PROJECT_DIR/backups"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
ARCHIVE="$BACKUP_DIR/backup-$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"
tar -czf "$ARCHIVE" -C "$PROJECT_DIR" source
echo "Created: $ARCHIVE"

mapfile -t backups < <(find "$BACKUP_DIR" -maxdepth 1 -type f -name 'backup-*.tar.gz' -printf '%T@ %p\n' | sort -rn | cut -d' ' -f2-)

for old_backup in "${backups[@]:7}"; do
    rm -- "$old_backup"
    echo "Removed old backup: $old_backup"
done
