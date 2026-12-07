#!/usr/bin/env bash

# loop over all of /srv/projects, get the db password from the secrets
# file, and then dump the database to ./sql/${PROJECT}.sql
# then gzip them all up into ./db-${DATENOW}.tar.gz

PROJECTS=/srv/projects
DB_USER=omekas
BASEDIR=/srv/backups/
CONTAINER="omeka-s-db-1"

mkdir -p ${BASEDIR}/sql

for PROJDIR in ${PROJECTS}/*/
do
    	PROJECT=$(basename $PROJDIR)
    	echo $PROJECT
	DB_PASSWORD=$(<"${PROJDIR}secrets/mariadb_password.txt")
	DB_CONTAINER="${PROJECT}-${CONTAINER}"
	docker exec $DB_CONTAINER mariadb-dump --user $DB_USER --password="$DB_PASSWORD" --all-databases > "${BASEDIR}/sql/${PROJECT}.sql"
done

# zip up all of the database dumps

mkdir -p ${BASEDIR}/db

tar -czf "${BASEDIR}/db/db.tar.gz" ${BASEDIR}/sql/*


