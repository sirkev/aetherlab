#!/bin/bash
# mount-disk.sh - Format and mount the persistent disk

set -e

DISK_ID="google-media-storage"
MOUNT_PATH="/mnt/media"
DEVICE_PATH="/dev/disk/by-id/$DISK_ID"

echo "Checking for disk $DEVICE_PATH..."

if [ ! -L "$DEVICE_PATH" ]; then
    echo "Error: Disk $DEVICE_PATH not found."
    exit 1
fi

# Check if formatted
if ! blkid "$DEVICE_PATH" > /dev/null; then
    echo "Formatting disk $DEVICE_PATH as ext4..."
    mkfs.ext4 -m 0 -E lazy_itable_init=0,lazy_journal_init=0,discard "$DEVICE_PATH"
else
    echo "Disk is already formatted."
fi

# Create mount point
if [ ! -d "$MOUNT_PATH" ]; then
    echo "Creating mount point $MOUNT_PATH..."
    mkdir -p "$MOUNT_PATH"
fi

# Mount disk
if ! mount | grep -q "$MOUNT_PATH"; then
    echo "Mounting $DEVICE_PATH to $MOUNT_PATH..."
    mount -o discard,defaults "$DEVICE_PATH" "$MOUNT_PATH"
else
    echo "Disk is already mounted."
fi

# Add to fstab for persistence
if ! grep -q "$MOUNT_PATH" /etc/fstab; then
    echo "Adding $DEVICE_PATH to /etc/fstab..."
    echo "$DEVICE_PATH $MOUNT_PATH ext4 discard,defaults,nofail 0 2" >> /etc/fstab
fi

# Set permissions
echo "Setting permissions for $MOUNT_PATH..."
chown -R 1000:1000 "$MOUNT_PATH"
chmod -R 775 "$MOUNT_PATH"

echo "Disk setup complete."
