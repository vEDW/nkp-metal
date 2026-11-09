#!/usr/bin/env bash

#------------------------------------------------------------------------------

# Copyright 2024 Nutanix, Inc
#
# Licensed under the MIT License;
#
# Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the “Software”),
# to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense,
# and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
# WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

#------------------------------------------------------------------------------

set -euo pipefail

# Script expects the following ENV vars to be set
#HOST_NAME=<hostname-to-be-set-for-bm-node>
#NODE_ID=<node-id-can-be-same-as-host-name>
#IFACE=<network-interafce-to-configure-ip>
#USER_NAME=<os-username-to-create>
#PASSWD=<os-username-to-create>
#SSH_PUBKEY_FILE=<ssh-public-key>
#USE_DHCP="false"  # true = DHCP, false = static
# ---- static values used only when USE_DHCP=false ----
#IP_CIDR="10.122.40.170/26"
#GATEWAY="10.122.40.129"
#DNS1="10.22.64.15"
#DNS2="10.22.64.16"
#DEVICE="auto" # Or explicitly specify a disk by passing device path like "/dev/sda"
#NODE_CONFIGS_DIR=./local/${NODE_ID}-configs # Directory to store local config data

BOOTSTRAP_TOKEN_CONF="./bootstrap_token.conf"
SSH_PUBKEY="$(cat "${SSH_PUBKEY_FILE}")"
OUT="${NODE_CONFIGS_DIR}/user-data"
ENC_PASSWD=$(mkpasswd -m sha-512 "${PASSWD}")

# Creating output node directory and placing empty metadata file there
mkdir -p ${NODE_CONFIGS_DIR}
touch ${NODE_CONFIGS_DIR}/meta-data

# Add NKP bootstrap token
cat "$BOOTSTRAP_TOKEN_CONF" > "$OUT"

cat >> "$OUT" <<EOF2

hostname: ${HOST_NAME}

install:
  device: ${DEVICE}
  auto: true
  reboot: true
  poweroff: false

users:
  - name: ${USER_NAME}
    passwd: "${ENC_PASSWD}"
    groups: [admin, wheel, sudo]
    sudo: "ALL=(ALL) NOPASSWD: ALL"
    shell: /bin/bash
    ssh_authorized_keys:
      - "${SSH_PUBKEY}"
EOF2

# append network section based on switch
if [ "$USE_DHCP" = "false" ]; then
  cat >> "$OUT" <<EOF_STATIC
stages:
  initramfs:
    - name: "write networkd static config"
      files:
        - path: /etc/systemd/network/05-${IFACE}.network
          permissions: 0644
          owner_string: root:root
          content: |
            [Match]
            Name=${IFACE}
            # Prefer MACAddress=... for maximum stability across renames

            [Network]
            Address=${IP_CIDR}
            Gateway=${GATEWAY}
            DNS=${DNS1}
            DNS=${DNS2}
EOF_STATIC
fi
# Now generate iso

xorriso -as mkisofs \
  -output hosted/cloud-configs/${NODE_ID}-cloud-config.iso \
  -volid cidata \
  -joliet -rock \
  ${NODE_CONFIGS_DIR}/user-data ${NODE_CONFIGS_DIR}/meta-data


echo "Generated: "
echo " Cloud-init : $OUT"
echo " Config ISO : hosted/cloud-configs/${NODE_ID}-cloud-config.iso"
