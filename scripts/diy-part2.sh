#!/bin/bash
set -euo pipefail

TARGET_IP="${LAN_IP:-192.168.2.199}"
BT_ENABLED="${ENABLE_BLUETOOTH:-false}"

for cfg in package/base-files/files/bin/config_generate package/base-files/luci2/bin/config_generate; do
  if [ -f "$cfg" ]; then
    sed -i "s/192\.168\.1\.1/${TARGET_IP}/g" "$cfg"
    echo "Updated default LAN IP to ${TARGET_IP} in ${cfg}"
  fi
done

if [ "${BT_ENABLED}" = "true" ]; then
  if [ -f ".config" ]; then
    cat >> .config <<'EOF'

# === Intel 7260 USB Bluetooth (8087:07dc) ===
CONFIG_PACKAGE_kmod-bluetooth=y
CONFIG_PACKAGE_ibt-firmware=y
EOF
    echo "Enabled Intel 7260 USB Bluetooth driver and firmware."
  else
    echo "Warning: .config not found; skipping Bluetooth options."
  fi
else
  echo "Bluetooth support skipped (ENABLE_BLUETOOTH=${BT_ENABLED})."
fi

echo "Applied diy-part2.sh customizations."
