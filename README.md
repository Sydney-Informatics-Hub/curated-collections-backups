# Backups

Backups of the Omeka S databases and files (multimedia assets and themes) are
sent to containers on Nectar's swift object storage.

db_dump.sh - looks at every project in /srv/projects, runs mariadb-dump
to get the sql, then tar.gzips it

backup_rclone.sh - uses rclone to sync all of the file storage in /pvol/projects
and also copies the gzip'd database dumps. The databases are saved for each
day. Object storage history is turned on for the container, so files in 
/pvol which change or are deleted get saved to another container.


