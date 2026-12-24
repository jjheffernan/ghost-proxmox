#!/usr/bin/env bash
_CS_DEFAULT_URL="https://raw.githubusercontent.com/jjheffernan/ghost-proxmox/main"
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")
# Copyright (c) 2021-2026 community-scripts ORG
# Author: Jonathan Heffernan (jjheffernan)
# License: MIT | https://github.com/jjheffernan/ghost-proxmox/raw/main/LICENSE
# Source: https://ghost.org/ | Github: https://github.com/TryGhost/Ghost

APP="Ghost"
var_tags="${var_tags:-cms;blog}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-2048}"
var_disk="${var_disk:-8}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
#var_arm64="${var_arm64:-yes}" # unset = ask the user; not yet verified on arm64
var_unprivileged="${var_unprivileged:-1}"
export var_ghost_url="${var_ghost_url:-}"

header_info "$APP"
variables
NSAPP="ghost-proxmox"
var_install="${NSAPP}-install"
export NSAPP var_install
color
catch_errors

function update_script() {
 header_info
 check_container_storage
 check_container_resources

 if [[ ! -d /var/www/ghost ]]; then
 msg_error "No ${APP} Installation Found!"
 exit
 fi

 MYSQL_VERSION="8.4" setup_mysql
 NODE_VERSION="24" NODE_MODULE="pnpm@latest" setup_nodejs
 ensure_dependencies git

 msg_info "Updating Ghost-CLI"
 $STD npm install -g ghost-cli@latest
 msg_ok "Updated Ghost-CLI"

 msg_info "Updating ${APP}"
 echo "ghost-user ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/ghost-user
 chmod 440 /etc/sudoers.d/ghost-user
 $STD sudo -u ghost-user -H sh -c "cd /var/www/ghost && ghost update --no-prompt"
 msg_ok "Updated ${APP}"
 msg_ok "Updated successfully!"
 exit
}

start
build_container
description

msg_ok "Completed Successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:2368${CL}"
echo -e "${INFO}${YW}MySQL credentials: ~/ghost.creds${CL}"
