#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: Jonathan Heffernan (jjheffernan)
# License: MIT | https://github.com/jjheffernan/ghost-proxmox/raw/main/LICENSE
# Source: https://ghost.org/ | Github: https://github.com/TryGhost/Ghost

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

msg_info "Installing Dependencies"
$STD apt install -y \
 git \
 libjemalloc2
msg_ok "Installed Dependencies"

MYSQL_VERSION="8.4" setup_mysql
if mysql --version 2>/dev/null | grep -qi mariadb; then
 msg_error "Ghost needs MySQL 8. MariaDB was installed instead."
 exit 1
fi
MYSQL_DB_NAME="ghost" MYSQL_DB_USER="ghost" setup_mysql_db
NODE_VERSION="24" NODE_MODULE="pnpm@latest" setup_nodejs

msg_info "Installing Ghost-CLI"
$STD npm install -g ghost-cli@latest
msg_ok "Installed Ghost-CLI"

msg_info "Creating Service"
$STD adduser --disabled-password --gecos "Ghost user" ghost-user
$STD usermod -aG sudo ghost-user
echo "ghost-user ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/ghost-user
chmod 440 /etc/sudoers.d/ghost-user
mkdir -p /var/www/ghost
chown -R ghost-user:ghost-user /var/www/ghost
chmod 775 /var/www/ghost
GHOST_URL="${var_ghost_url:-http://localhost:2368}"
$STD sudo -u ghost-user -H sh -c "cd /var/www/ghost && ghost install --db=mysql --dbhost=127.0.0.1 --dbuser=$(printf '%q' "$MYSQL_DB_USER") --dbpass=$(printf '%q' "$MYSQL_DB_PASS") --dbname=$(printf '%q' "$MYSQL_DB_NAME") --url=$(printf '%q' "$GHOST_URL") --no-prompt --no-setup-nginx --no-setup-ssl --no-setup-mysql --enable --start --ip 0.0.0.0"
msg_ok "Created Service"

motd_ssh
customize
cleanup_lxc
