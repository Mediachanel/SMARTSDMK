#!/bin/bash
set -Eeuo pipefail
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

# Resolve the physical USB by UUID rather than its changeable device name.
usb_target=$(findmnt -rn -S UUID=860451E70451DB2F -o TARGET)
if [[ -z "$usb_target" ]] || ! mountpoint -q "$usb_target"; then
  echo "Backup dibatalkan: USB 860451E70451DB2F tidak terpasang" >&2
  exit 1
fi

exec /usr/bin/docker run --rm --network none --user 0 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v /usr/bin/docker:/usr/bin/docker:ro \
  -v /DATA:/DATA:rw \
  --mount "type=bind,source=$usb_target,target=/usb" \
  -e USB_MOUNT=/usb node:20-bookworm-slim \
  /DATA/AppData/sistem-informasi/source/scripts/backup-daily.sh
