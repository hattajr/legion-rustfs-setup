#!/usr/bin/env bash
set -euo pipefail

echo '=== RustFS disk repurpose script ==='
echo 'This will WIPE /dev/sda1 and set it up for RustFS.'
read -r -p 'Are you sure? (yes/no): ' confirm
[[ "$confirm" == "yes" ]] || { echo 'Aborted.'; exit 1; }

# Unmount old NTFS mount
if mountpoint -q /hdd; then
  echo 'Unmounting /hdd...'
  umount /hdd || umount -l /hdd
fi

# Format to ext4
echo 'Formatting /dev/sda1 as ext4...'
mkfs.ext4 -L rustfs-hdd /dev/sda1

# Create mountpoint and mount now
echo 'Mounting at /srv/rustfs...'
mkdir -p /srv/rustfs
mount /dev/sda1 /srv/rustfs

# Persist in fstab by UUID
uuid=$(blkid -s UUID -o value /dev/sda1)
if ! grep -q "$uuid" /etc/fstab; then
  echo "UUID=$uuid /srv/rustfs ext4 defaults,nofail 0 2" >> /etc/fstab
  echo 'Added to /etc/fstab'
else
  echo 'Already in /etc/fstab'
fi

# Prepare RustFS directories
echo 'Creating RustFS data/log directories...'
mkdir -p /srv/rustfs/data /srv/rustfs/logs
chown -R 10001:10001 /srv/rustfs/data /srv/rustfs/logs
chmod 0755 /srv/rustfs/data /srv/rustfs/logs

echo
echo '=== Done ==='
echo 'Verify:'
findmnt -o TARGET,SOURCE,FSTYPE,SIZE,USED,AVAIL /srv/rustfs
stat -c '%A %a %u:%g %U:%G %n' /srv/rustfs /srv/rustfs/data /srv/rustfs/logs
