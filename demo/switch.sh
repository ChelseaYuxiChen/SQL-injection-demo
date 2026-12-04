#!/bin/bash
# Usage: ./demo/switch.sh vuln | fixed
# Copies the chosen version of the PHP files into the running web container (no restart needed).
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
case "$1" in
  vuln)  SRC="$DIR/vulnerable" ;;
  fixed) SRC="$DIR/fixed" ;;
  *) echo "Usage: $0 vuln|fixed"; exit 1 ;;
esac
C=www-10.9.0.5
D=/var/www/SQL_Injection
for f in unsafe_home.php unsafe_edit_frontend.php unsafe_edit_backend.php defense/unsafe.php; do
  docker cp "$SRC/$f" "$C:$D/$f"
done
echo "Switched to: $1"
