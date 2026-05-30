# RustFS homelab setup

This repo holds a simple Docker-based RustFS setup for this machine.

## What RustFS is

RustFS is a high-performance, S3-compatible object storage server written in Rust. It is positioned as an open-source alternative in the MinIO/Ceph-compatible space.

Important homelab note: the official single-node single-disk Docker setup is easy to run, but it does **not** add redundancy by itself. If you use only one host and one disk path, treat it like a convenient S3 server, not a highly available storage cluster.

## What I checked on this machine

- OS: Ubuntu 24.04.4 LTS
- Docker: 29.5.2
- Docker Compose: v5.1.4
- User: `hattajr`
- Docker group access: yes
- Repo path: `/home/hattajr/Dev/rustfs-setup`
- Current path permissions:
  - `/home/hattajr` = `750`
  - `/home/hattajr/Dev` = `755`
  - `/home/hattajr/Dev/rustfs-setup` = `775`

Those directory permissions are fine for keeping the setup files in git. The main RustFS permission issue is inside the bind-mounted data/log paths, because the RustFS container runs as UID/GID `10001:10001`.

## Permission model

Official RustFS docs note that the container runs as non-root user `rustfs` with UID `10001`. If you bind-mount host directories, those directories must be writable by UID `10001` or RustFS will fail with permission errors.

This repo handles that with a helper service:

- `rustfs-perms` runs once as root in a tiny Alpine container
- it `chown`s `./state/data` and `./state/logs` to `10001:10001`
- RustFS then starts after permissions are corrected

## Files

- `compose.yaml` - minimal RustFS deployment with a permission-fix helper
- `.env.example` - environment variables to copy into `.env`
- `scripts/prepare-host-paths.sh` - creates local bind-mount directories and fixes ownership

## Quick start

1. Copy the example env file:

   ```bash
   cd ~/Dev/rustfs-setup
   cp .env.example .env
   ```

2. Edit `.env` and change the credentials.

3. Prepare the bind-mount directories:

   ```bash
   ./scripts/prepare-host-paths.sh
   ```

4. Start RustFS:

   ```bash
   docker compose up -d
   ```

5. Check logs:

   ```bash
   docker compose logs -f rustfs
   ```

6. Check health:

   ```bash
   curl http://localhost:9000/health
   curl http://localhost:9001/rustfs/console/health
   ```

## Access

- S3 API: `http://<host>:9000`
- Console: `http://<host>:9001`

RustFS docs and examples often show default credentials like `rustfsadmin`, but you should replace them before exposing the service to your LAN or the internet.

## Test with MinIO client (`mc`)

```bash
mc alias set rustfs http://localhost:9000 "$RUSTFS_ACCESS_KEY" "$RUSTFS_SECRET_KEY"
mc mb rustfs/test-bucket
mc ls rustfs
```

## Storage notes for a homelab

Based on the official docs:

- local SSD/NVMe is preferred
- avoid NFS as the storage backend
- keep the storage directory exclusive to RustFS
- enable TLS before exposing it broadly
- keep backups separate from the RustFS data path

## Sources used

- https://docs.rustfs.com/installation/docker/
- https://github.com/rustfs/rustfs
- https://github.com/rustfs/rustfs/blob/main/docker-compose.yml
- https://github.com/rustfs/rustfs/blob/main/docker-compose-simple.yml
