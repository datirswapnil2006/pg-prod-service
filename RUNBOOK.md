# PostgreSQL Production Service Run-Book

## 1. Installation & Provisioning
- Provisioned Ubuntu 22.04 (`ubuntu/jammy64`) VM via Vagrant/VirtualBox.
- PostgreSQL service active on `127.0.0.1:5432` (`sudo systemctl status postgresql`).

## 2. Security & Role-Based Access Control (RBAC)
- Revoked default `PUBLIC` privileges on `prod_db`.
- **`admin`**: Full privileges (`CREATEDB`, `CREATEROLE`, `ALL` on `prod_db`).
- **`app_user`**: Read/write DML (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) on `public` schema.
- **`read_only`**: Read-only (`SELECT`) on `public` schema.

## 3. Automated Backups & Retention
- Script: `/usr/local/bin/pg_prod_backup.sh` (`pg_dump prod_db | gzip`).
- Schedule: Daily at `02:00` via root `crontab`.
- Retention: Deletes `.sql.gz` archives older than 7 days (`find -mtime +7 -delete`).

## 4. Monitoring (Grafana & Prometheus)
- Import `grafana_pg_dashboard.json` into Grafana.
- Tracks Active Connections, Buffer Cache Hit Ratio (%), and Transactions/sec.
