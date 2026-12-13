# Linux Backup and Restore Capstone

A beginner-friendly Fedora 45 project that creates compressed backups, restores them for verification, and automates daily backups with cron.

## How it works

![Backup and restore workflow](images/backup-workflow.png)

## Project files

![Project folder map](images/project-folder-map.png)

## Daily automation

![Daily backup schedule](images/daily-backup-schedule.png)

## Run a backup manually

```bash
~/backup-project/backup.sh
```

The script creates a timestamped `.tar.gz` archive under `backups/` and keeps the newest seven archives. Output from manual and scheduled runs can be recorded in `cron.log`.

## Verify the latest archive

```bash
latest_backup=$(find ~/backup-project/backups -maxdepth 1 -type f -name 'backup-*.tar.gz' -printf '%T@ %p\n' | sort -rn | head -1 | cut -d' ' -f2-)
tar -tzf "$latest_backup"
```

See [PROJECT.md](PROJECT.md) for the full step-by-step notes and [cron.log](cron.log) for the manual run record.
