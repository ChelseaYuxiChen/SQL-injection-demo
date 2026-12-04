#!/bin/bash
# Restores the credential table (salaries, passwords, profiles) to its original state.
DIR="$(cd "$(dirname "$0")" && pwd)"
if docker exec -i mysql-10.9.0.6 mysql -uroot -pdees sqllab_users < "$DIR/../image_mysql/sqllab_users.sql" 2>&1 | grep -v "Using a password"; then
  echo "Database reset FAILED (see error above)."; exit 1
fi
echo "Database reset."
