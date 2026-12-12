#!/bin/sh
# Replaces /app/pb_data with an archive of /app/backup.sh, named as it is in /backups. Everything
# in pb_data goes except PocketBase's own backups/, which is not in the archive and is kept as it is.
#
# Run in a new container of the api image, with the api stopped. From backend/
# (docs/deploying/first-setup.md, "Restore a backup"):
#
#   kamal app stop -c kamal/api.yml -d production
#   kamal app exec -c kamal/api.yml -d production 'sh /app/restore.sh pb_data-<date>.tar.gz'
#   kamal app start -c kamal/api.yml -d production --version <the running version>
set -eu

archive="/backups/${1:?usage: restore.sh pb_data-<date>.tar.gz, one of: $(ls /backups)}"
[ -f "$archive" ] || { echo "No $archive. There are: $(ls /backups | tr "\n" " ")" >&2; exit 1; }

find /app/pb_data -mindepth 1 -maxdepth 1 ! -name backups -exec rm -rf {} +
tar xzf "$archive" -C /app
echo "Restored $(basename "$archive")."
