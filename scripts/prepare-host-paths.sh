#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

mkdir -p state/data state/logs

echo "Before permission fix:"
stat -c '%A %a %u:%g %U:%G %n' state state/data state/logs

echo
echo "Fixing ownership to UID/GID 10001 using a temporary Alpine container..."
docker run --rm \
  -u root \
  -v "$(pwd)/state/data:/data" \
  -v "$(pwd)/state/logs:/logs" \
  alpine:3.22 \
  sh -c 'chown -R 10001:10001 /data /logs && chmod 0755 /data /logs'

echo
echo "After permission fix:"
stat -c '%A %a %u:%g %U:%G %n' state state/data state/logs

echo
echo "Host paths are ready for RustFS."
