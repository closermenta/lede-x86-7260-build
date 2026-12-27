#!/bin/bash
set -euo pipefail

add_feed() {
  local line="$1"
  grep -Fq "$line" feeds.conf.default || echo "$line" >> feeds.conf.default
}

add_feed "src-git passwall_packages https://github.com/Openwrt-Passwall/openwrt-passwall-packages.git;main"
add_feed "src-git passwall https://github.com/Openwrt-Passwall/openwrt-passwall.git;main"
add_feed "src-git openclash https://github.com/vernesong/OpenClash.git;master"
add_feed "src-git istore https://github.com/linkease/istore.git;main"
