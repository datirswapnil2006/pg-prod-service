#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="/var/backups/postgresql/prod_db"
sudo mkdir -p "$BACKUP_DIR"
sudo chown postgres:postgres "$BACKUP_DIR"

sudo tee /usr/local/bin/pg_prod_backup.sh > /dev/null << 'SCRIPT'
#!/usr/bin/env bash
set -euo pipefail
DB="prod_db"
DIR="/var/backups/postgresql/prod_db"
TS=$(date +%F_%H-%M-%S)
sudo -u postgres pg_dump "$DB" | gzip > "${DIR}/${DB}_${TS}.sql.gz"
find "$DIR" -name "${DB}_*.sql.gz" -type f -mtime +7 -delete
SCRIPT

sudo chmod +x /usr/local/bin/pg_prod_backup.sh
CRON_LINE="0 2 * * * /usr/local/bin/pg_prod_backup.sh >> /var/log/pg_prod_backup.log 2>&1"
(sudo crontab -l 2>/dev/null | grep -v 'pg_prod_backup.sh' || true; echo "$CRON_LINE") | sudo crontab -

echo "Running initial backup test..."
sudo /usr/local/bin/pg_prod_backup.sh
ls -lh "$BACKUP_DIR"
