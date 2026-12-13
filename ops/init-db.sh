#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"
# Password policy, schema and least-privilege users. Safe to run again.
installed=$(echo "SELECT COUNT(*) FROM mysql.component WHERE component_urn='file://component_validate_password'" | mysql_root -N)
[ "$installed" = "0" ] && echo "INSTALL COMPONENT 'file://component_validate_password'" | mysql_root
mysql_root <<SQL
SET PERSIST validate_password.length = 13;
SET PERSIST validate_password.policy = 'MEDIUM';
SET PERSIST validate_password.special_char_count = 1;
SQL
mysql_root < "$(dirname "$0")/../app/sql/schema.sql"
mysql_root <<SQL
CREATE USER IF NOT EXISTS 'admin'@'%' IDENTIFIED BY '$(secret_value admin_password)';
CREATE USER IF NOT EXISTS 'app_rw'@'%' IDENTIFIED BY '$(secret_value app_rw_password)';
CREATE USER IF NOT EXISTS 'app_ro'@'%' IDENTIFIED BY '$(secret_value app_ro_password)';
CREATE USER IF NOT EXISTS 'exporter'@'%' IDENTIFIED BY '$(secret_value exporter_password)' WITH MAX_USER_CONNECTIONS 3;
GRANT ALL PRIVILEGES ON campus.* TO 'admin'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON campus.* TO 'app_rw'@'%';
GRANT SELECT ON campus.* TO 'app_ro'@'%';
GRANT PROCESS, REPLICATION CLIENT, SELECT ON *.* TO 'exporter'@'%';
SQL
echo "Database ready"
