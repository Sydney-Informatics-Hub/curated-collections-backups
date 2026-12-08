# Backups

Backups of the Omeka S databases and files (multimedia assets and themes) are
sent to Nectar's Swift object storage.

## db_dump.sh

looks at every project in /srv/projects, runs mariadb-dump to get the sql,
then tar.gzips it into db.tar.gz

## backup_rclone.sh

Uses rclone to sync the contents of /pvol/projects to $CONTAINER/files (where
$CONTAINER is the Swift container for backups)

Also uses rclone to copy db.tar.gz to $CONTAINER/db/db-YYYYMMDD.tar.gz - we can
keep multiple copies of the databases because they're relatively lightweight.

Object versioning is turned on for $CONTAINER, which means that when an object is
modified or deleted, previous versions are saved in a second Swift container.

## Setup and authentication


