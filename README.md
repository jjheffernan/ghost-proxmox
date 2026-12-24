# Ghost

Community-scripts style LXC helper for [Ghost](https://ghost.org/). Upstream removed the official helper because it used MariaDB. This one installs Ghost 6 with MySQL 8.4, Node 24, and Ghost-CLI.

## Install

On the Proxmox host as root:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/jjheffernan/ghost-proxmox/main/ct/ghost-proxmox.sh)"
```

Default guest: Debian 13, 2 CPU, 2048 MB RAM, 8 GB disk, unprivileged. Open `http://<ct-ip>:2368`, then finish setup at `/ghost`.

Optional site URL:

```bash
var_ghost_url=https://your.domain bash -c "$(curl -fsSL https://raw.githubusercontent.com/jjheffernan/ghost-proxmox/main/ct/ghost-proxmox.sh)"
```

## Update

Inside the container:

```bash
update
```

That updates MySQL, Node, Ghost-CLI, and Ghost.
