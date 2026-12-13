# Linux Backup and Restore Capstone

## Project goal

Create compressed backups of a sample folder, restore an archive, automate backups with Bash, and schedule the script to run daily with cron.

## Environment

- OS: Fedora 45
- Shell: Bash
- Project directory: `/home/dipanshu/backup-project`
- Backup schedule: Daily at 6:00 AM system local time

## Project layout

```text
~/backup-project/
├── source/
│   ├── notes.txt
│   └── readme.txt
├── backups/
├── restored/
│   └── source/
├── backup.sh
└── cron.log                 # created after cron runs
```

## Create sample files

```bash
mkdir -p ~/backup-project/source
printf 'First sample file\n' > ~/backup-project/source/notes.txt
printf 'Backup practice\n' > ~/backup-project/source/readme.txt
```

`mkdir -p` creates the folder tree if needed. `>` writes the text to a file, replacing its contents if it already exists.

## Create and inspect a manual archive

```bash
mkdir -p ~/backup-project/backups
tar -czf ~/backup-project/backups/backup-$(date +%Y%m%d-%H%M%S).tar.gz -C ~/backup-project source
ls -lh ~/backup-project/backups
```

`tar -czf` creates a gzip-compressed archive. `-C` changes to the project directory before adding `source`, so the archive contains a clean `source/` path.

List the archive contents without extracting it:

```bash
tar -tzf ~/backup-project/backups/backup-YYYYMMDD-HHMMSS.tar.gz
```

Replace the example archive name with the actual filename. The verified archive contained `source/`, `source/notes.txt`, and `source/readme.txt`.

## Restore and compare

```bash
mkdir -p ~/backup-project/restored
tar -xzf ~/backup-project/backups/backup-YYYYMMDD-HHMMSS.tar.gz -C ~/backup-project/restored
find ~/backup-project/restored -type f -print
diff -r ~/backup-project/source ~/backup-project/restored/source
```

No output from `diff` means the restored files match the originals. This comparison completed with no differences.

## Automated backup script

The script creates a timestamped archive and removes archives beyond the newest seven:

```bash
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
```

It was saved as `~/backup-project/backup.sh`, made executable, and run successfully:

```bash
chmod +x ~/backup-project/backup.sh
~/backup-project/backup.sh
```

The script created a valid archive containing both source files. At the last check, there were four archives, so the seven-backup limit had not yet been reached.

## Cron schedule

The `crond` service was active and `crontab` was available. This entry is installed in the `dipanshu` user's crontab:

```cron
0 6 * * * /home/dipanshu/backup-project/backup.sh >> /home/dipanshu/backup-project/cron.log 2>&1
```

It runs daily at 6:00 AM and appends output and errors to `cron.log`. Verify the schedule with:

```bash
crontab -l
```

After the first scheduled run, check its log and the new archive:

```bash
tail -20 ~/backup-project/cron.log
ls -lt ~/backup-project/backups
```

## Lessons learned

- A backslash continues a shell command only when it is the final character on a line.
- `tar -tzf` lists a compressed archive; `tar -xzf` extracts it.
- Restoring into a separate folder protects the original files during a restore test.
- Cron uses the crontab owner's permissions. This job belongs to the regular user because it operates in that user's home directory.

