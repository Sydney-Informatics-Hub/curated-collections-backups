#!/usr/bin/env bash

# get a file lock on omeka-rclone.lock and fail if it can't

exec 9>/srv/backups/omeka-rclone.lock
flock -n 9 || { echo "backup already running" >&2; exit 1; }

export RCLONE_CONFIG=/srv/backups/.secrets/rclone.conf
PROJECTVOLS=/pvol/projects
BASEDIR=/srv/backups/
REMOTE="nectar:cc-sih-multitenant-backup"
LOG="/srv/backups/log/rclone.log"
DB_DUMP="/srv/backups/db/db.tar.gz"

printf -v DATENOW "%(%Y%m%d)T" -1

# files which changed or are deleted locally get moved to
# archive/$DATENOW instead of vanishing

rclone sync "$PROJECTVOLS" "$REMOTE/files" \
       --one-file-system \
       --log-file "$LOG" \
       --log-level INFO

rclone copyto "$DB_DUMP" "$REMOTE/db/db-${DATENOW}.tar.gz" \
       --log-file "$LOG" \
       --log-level INFO

rclone delete "$REMOTE/archive" --min-age 90d --log-file "$LOG"
rclone rmdirs "$REMOTE/archive" --leave-root --log-file "$LOG"
rclone delete "$REMOTE/db" --min-age 90d --log-file "$LOG"
