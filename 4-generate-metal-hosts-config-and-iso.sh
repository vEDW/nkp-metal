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

#check if bootstrap-token.conf file exists
if [[ ! -f "./bootstrap_token.conf" ]]; then
    echo "bootstrap-token file not found. Please run 3-get-nkp-bootstrap-token.sh first to generate the bootstrap-token file."
    exit 1
fi

#get node name 
read -p "Enter the node name (e.g. node1): " NODE_NAME
if [[ -z "$NODE_NAME" ]]; then
    echo "Node name cannot be empty. Please provide a valid node name."
    exit 1
fi

#get ip address
read -p "Enter the node IP address with mask (e.g. 10.38.207.145/24): " NODE_IP
if [[ -z "$NODE_IP" ]]; then
    echo "Node IP address cannot be empty. Please provide a valid IP address."
    exit 1
fi
#validate IP address format
if ! [[ $NODE_IP =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/[0-9]+$ ]]; then
    echo "Invalid IP address format. Please provide a valid IP address with mask (e.g. 10.38.207.145/24)."
    exit 1
fi
#get gateway address
read -p "Enter the node gateway address (e.g. 10.38.207.1): " NODE_GATEWAY
if [[ -z "$NODE_GATEWAY" ]]; then
    echo "Node gateway address cannot be empty. Please provide a valid gateway address."
    exit 1
fi
#get DNS server address
read -p "Enter the node DNS server address (e.g. 10.38.207.10): " NODE_DNS
if [[ -z "$NODE_DNS" ]]; then
    echo "Node DNS server address cannot be empty. Please provide a valid DNS server address."
    exit 1
fi

#get password for ironstack user
read -s -p "Enter the password for the ironstack user: " NODE_PASSWD
echo
if [[ -z "$NODE_PASSWD" ]]; then
    echo "Password cannot be empty. Please provide a valid password."
    exit 1
fi
#double check password
read -s -p "Confirm the password for the ironstack user: " NODE_PASSWD2
echo
if [[ "$NODE_PASSWD" != "$NODE_PASSWD2" ]]; then
    echo "Passwords do not match. Please run the script again and provide matching passwords."
    exit 1
fi

export HOST_NAME=$NODE_NAME
export NODE_ID=$NODE_NAME
export NODE_CONFIGS_DIR="./local/${NODE_ID}-configs"
mkdir -p ${NODE_CONFIGS_DIR}
ssh-keygen -q -t rsa -N '' -f ${NODE_CONFIGS_DIR}/${NODE_ID} # or EXISTING_SSH_PUB_KEY=<existing-ssh-public-key>; cp ${EXISTING_SSH_PUB_KEY} ${NODE_CONFIGS_DIR}/${NODE_ID}.pub 
export IFACE="enp99s0f1np1"
export USER_NAME=ironstack
export PASSWD="$NODE_PASSWD"
export SSH_PUBKEY_FILE="${NODE_CONFIGS_DIR}/${NODE_ID}.pub"
export USE_DHCP="false"  # true = DHCP, false = static
# ---- static values used only when USE_DHCP=false ----
export IP_CIDR="${NODE_IP}"
export GATEWAY="${NODE_GATEWAY}"
export DNS1="${NODE_DNS}"
export DNS2="${NODE_DNS}"
export DEVICE="auto" # Explicitly specify a disk by passing device path like "/dev/sda" 

echo "Generating cloud-init config for node: ${HOST_NAME} with IP: ${IP_CIDR}, Gateway: ${GATEWAY}, DNS1: ${DNS1}, DNS2: ${DNS2}, Device: ${DEVICE}, User: ${USER_NAME} and SSH Public Key: ${SSH_PUBKEY_FILE}"
echo "press enter to continue or CTRL-C to cancel"
read

./generate_cloud_config.sh
