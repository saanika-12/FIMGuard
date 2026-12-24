#!/bin/bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="/var/lib/fimguard"
WEB_DIR="/var/www/html/fimguard"
CGI_DIR="/usr/lib/cgi-bin"

echo "========================================"
echo "       FIMGuard Web Installation"
echo "========================================"

if [[ "$EUID" -ne 0 ]]; then
    echo "Run using: sudo bash setup-web.sh"
    exit 1
fi

echo "[1/8] Checking dependencies..."

for cmd in apache2 apache2ctl a2enmod a2enconf sha256sum realpath find mktemp; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing dependency: $cmd"
        exit 1
    fi
done

echo "[2/8] Checking project files..."

for file in baseline.sh compare.sh manifest_reader.sh report.sh ui.sh; do
    if [[ ! -f "$PROJECT_DIR/$file" ]]; then
        echo "Missing project file: $file"
        exit 1
    fi
done

for file in test baseline scan reports download; do
    bash -n "$PROJECT_DIR/website/backend/fimguard-$file.cgi"
done

test -f "$PROJECT_DIR/website/index.html"
test -f "$PROJECT_DIR/website/dashboard/index.html"
test -d "$PROJECT_DIR/demo_files"

if [[ -e "$APP_DIR" || -e "$WEB_DIR" || -e /etc/apache2/conf-available/fimguard-local.conf ]]; then
    echo "Existing FIMGuard installation detected."
    echo "Installation stopped to preserve existing files."
    exit 1
fi

for file in test baseline scan reports download; do
    if [[ -e "$CGI_DIR/fimguard-$file.cgi" ]]; then
        echo "Existing FIMGuard CGI script detected."
        exit 1
    fi
done

echo "[3/8] Creating application directories..."

mkdir -p "$APP_DIR/scripts"
mkdir -p "$APP_DIR/demo_files"
mkdir -p "$APP_DIR/manifests"
mkdir -p "$APP_DIR/reports"
mkdir -p "$WEB_DIR/dashboard"

echo "[4/8] Installing Bash engine..."

for file in baseline.sh compare.sh manifest_reader.sh report.sh ui.sh; do
    install -m 644 "$PROJECT_DIR/$file" "$APP_DIR/scripts/$file"
done

sed -i 's|report_dir="$project_dir/reports"|report_dir="/var/lib/fimguard/reports"|' \
    "$APP_DIR/scripts/report.sh"

grep -Fq 'report_dir="/var/lib/fimguard/reports"' \
    "$APP_DIR/scripts/report.sh"

cp -a "$PROJECT_DIR/demo_files/." "$APP_DIR/demo_files/"

echo "[5/8] Configuring permissions..."

chown -R root:root "$APP_DIR"
chmod -R u=rwX,go=rX "$APP_DIR"

chown www-data:www-data "$APP_DIR/manifests"
chown www-data:www-data "$APP_DIR/reports"

chmod 700 "$APP_DIR/manifests"
chmod 700 "$APP_DIR/reports"

echo "[6/8] Installing CGI backend..."

for file in test baseline scan reports download; do
    install -m 755 \
        "$PROJECT_DIR/website/backend/fimguard-$file.cgi" \
        "$CGI_DIR/fimguard-$file.cgi"
done

echo "[7/8] Deploying website..."

install -m 644 "$PROJECT_DIR/website/index.html" \
    "$WEB_DIR/index.html"

install -m 644 "$PROJECT_DIR/website/dashboard/index.html" \
    "$WEB_DIR/dashboard/index.html"

echo "[8/8] Configuring Apache..."

a2enmod cgid
a2enconf serve-cgi-bin

cat > /etc/apache2/conf-available/fimguard-local.conf <<'APACHE'
<Directory "/usr/lib/cgi-bin">
    Require local
</Directory>
APACHE

a2enconf fimguard-local

apache2ctl configtest
service apache2 restart

echo "========================================"
echo "Installation completed successfully!"
echo "Homepage: http://localhost/fimguard/"
echo "Dashboard: http://localhost/fimguard/dashboard/"
echo "========================================"
