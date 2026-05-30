# Legion RustFS Setup

Docker Compose deployment of [RustFS](https://github.com/rustfs/rustfs) — a high-performance, S3-compatible object storage server — for the Legion homelab.

## Prerequisites

- Docker 29+ and Docker Compose v5
- A dedicated disk mounted at `/srv/rustfs` (ext4/xfs recommended)
- The disk must be owned by UID/GID `10001` (RustFS runs as non-root user `rustfs`)

## Quick start

```bash
# 1. Configure credentials
cp .env.example .env
# Edit .env — change both access key and secret key

# 2. Prepare the data directory (one-time)
sudo mkdir -p /srv/rustfs/data /srv/rustfs/logs
sudo chown -R 10001:10001 /srv/rustfs/data /srv/rustfs/logs

# 3. Start
docker compose up -d

# 4. Verify
curl http://localhost:9000/health
curl http://localhost:9001/rustfs/console/health
```

The `rustfs-perms` helper container also ensures correct ownership on every start.

## Access

| Service  | URL                        |
|----------|----------------------------|
| S3 API   | `http://<host>:9000`       |
| Console  | `http://<host>:9001`       |

## Files

| File            | Purpose                                  |
|-----------------|------------------------------------------|
| `compose.yaml`  | Deployment with permission-fix helper    |
| `.env.example`  | Environment variable template            |
| `.env`          | Secrets (gitignored, never committed)    |

## Testing with MinIO client

```bash
mc alias set rustfs http://localhost:9000 "$RUSTFS_ACCESS_KEY" "$RUSTFS_SECRET_KEY"
mc mb rustfs/test-bucket
mc ls rustfs
```

## Storage notes

- Prefer local SSD/NVMe — avoid NFS as the backend
- Keep the storage directory exclusive to RustFS
- Enable TLS before exposing beyond LAN
- Single-disk mode has no redundancy — back up separately
