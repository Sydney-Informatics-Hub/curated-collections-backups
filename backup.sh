#!/usr/bin/env bash

source /srv/backups/.secrets/os_credentials.sh

printf -v DATENOW "%(%Y%m%d)T" -1

BASEDIR=/srv/backups

SQL=${BASEDIR}/sql
TODAY="${BASEDIR}/_days/${DATENOW}"

mkdir -p $TODAY

CONTAINER=cc-sih-multitenant-backup

cp $SQL/*.sql $TODAY/

tar -czf "db-${TODAY}.tar.gz" $SQL/*.sql

for SQLFILE in $TODAY/*.sql
do
	BASEFILE=$(basename $SQLFILE)
	OBJECT="${DATENOW}/${BASEFILE}"
	echo "${BASEFILE} => ${OBJECT}"
	/snap/bin/uv run --project /srv/backups/ \
	    swift upload --skip-container-put \
	                 --object-name $OBJECT \
	                 $CONTAINER $SQLFILE
done



