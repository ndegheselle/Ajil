#!/bin/sh
# Archives /app/pb_data into /backups/pb_data-<date>.tar.gz and keeps the newest $KEEP (10).
# /backups is the environment's /var/lib/ajil/<environment>/backups on the server
# (backend/kamal/api.yml).
#
# Run in a new container of the api image, with the api stopped so that SQLite has no write in
# flight and the copy is consistent. scripts/deploy.sh does it before every deploy; by hand, from
# backend/ (docs/deploying/first-setup.md, "Back up"):
#
#   kamal app stop -c kamal/api.yml -d production
#   kamal app exec -c kamal/api.yml -d production 'sh /app/backup.sh'
#   kamal app start -c kamal/api.yml -d production --version <the running version>
set -eu

KEEP="${KEEP:-10}"
name="pb_data-$(date +%Y%m%d-%H%M%S).tar.gz"

# PocketBase's own backups/ is left out: it is already a copy.
tar czf "/backups/$name" --exclude pb_data/backups -C /app pb_data
echo "Wrote $name ($(du -h "/backups/$name" | cut -f1))."

# Newest first; everything after the first $KEEP goes.
ls -1t /backups/pb_data-*.tar.gz | tail -n +"$((KEEP + 1))" | while read -r old; do
    echo "Removing $(basename "$old")"
    rm -f "$old"
done
