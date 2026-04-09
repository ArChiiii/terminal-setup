# Docker

## Fix Permission Denied on Docker Socket

**Problem:** `permission denied while trying to connect to the Docker daemon socket at unix:///var/run/docker.sock`

**Cause:** Your user isn't in the `docker` group, which owns `/var/run/docker.sock`.

### Fix (requires sudo or sysadmin)

```bash
# Add your user to the docker group
sudo usermod -aG docker $USER

# Apply without logging out
newgrp docker

# Verify
docker ps
```

> **Note:** `newgrp` only applies to the current shell. For all sessions, **log out and back in**.

> **No sudo?** Ask your sysadmin to run: `sudo usermod -aG docker <your-username>`

### Check your groups

```bash
# See what groups you belong to
groups

# Check if docker group exists
getent group docker
```

### Temporary workaround (not recommended)

```bash
# Opens the socket to all users -- security risk on shared machines
sudo chmod 666 /var/run/docker.sock
```

> **Warning:** This resets on daemon restart and is insecure on multi-user systems like DGX. Use the group method instead.
