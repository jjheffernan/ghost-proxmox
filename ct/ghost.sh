#!/usr/bin/env bash
exec bash -c "$(curl -fsSL "${COMMUNITY_SCRIPTS_URL:-https://raw.githubusercontent.com/jjheffernan/ghost-proxmox/main}/ct/ghost-proxmox.sh")"
