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


# Prompt the user for the download link
echo 'open browser to site : https://portal.nutanix.com/page/downloads?product=nkp , go to the drop-down menu, select "NKP Operating system images" and find "NKP Node OS Image (Ubuntu Linux 24.04 - CIS Hardened) for Bare Metal" '
read -p "Enter 'NKP airgap bundle' download link: " url < /dev/tty

# Check if URL is empty
if [ -z "$url" ]; then
    echo "No URL provided. Exiting."
    exit 1
fi

#check if previous nkp-ubuntu-24.04-release-amd64.iso file is present
if [ -f "hosted/isos/nkp-ubuntu-24.04-release-amd64.iso" ]; then
    echo "nkp-ubuntu-24.04-release-amd64.iso already exists. Skipping download."
else
    # Download the file with wget and check for errors
    wget -O hosted/isos/nkp-ubuntu-24.04-release-amd64.iso "$url"
    if [ $? -ne 0 ]; then
        echo "Download failed. Exiting."
        exit 1
    fi
fi
