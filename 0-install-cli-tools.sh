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

# Check if the following tools are installed and, if not, install them
# docker, xorriso


# test if docker is present and working for this user.
DOCKERTEST=$(docker ps > /dev/null 2>&1; echo $?)
if [ $DOCKERTEST -ne 0 ]; then
    echo "Docker is not installed or not working for this user. Please install Docker and ensure it is running before proceeding."
    exit 1
fi

#test if nkp cli is present.
NKPCLITEST=$(nkp version > /dev/null 2>&1; echo $?)
if [ $NKPCLITEST -ne 0 ]; then
    echo "Nutanix NKP CLI is not installed. Please install the NKP CLI before proceeding. You can download it from https://portal.nutanix.com/page/downloads?product=nkp"
    exit 1
else
    echo "nkp cli present"
fi

# test if xorriso is present and install if needed. take linux os into consideration.
XORRISOTEST=$(xorriso -version > /dev/null 2>&1; echo $?)
if [ $XORRISOTEST -ne 0 ]; then
    echo "xorriso is not installed. Attempting to install xorriso..."
    if [ -f /etc/debian_version ]; then
        sudo apt-get update && sudo apt-get install -y xorriso
    elif [ -f /etc/redhat-release ]; then
        sudo yum install -y xorriso
    else
        echo "Unsupported Linux distribution. Please install xorriso manually."
        exit 1
    fi
else
    echo "xorriso is already present"
fi

# get caddy docker image if not present
CADDYTEST=$(docker images -q caddy:latest 2> /dev/null)
if [ -z "$CADDYTEST" ]; then
    echo "Caddy Docker image not found. Pulling caddy:latest..."
    docker pull caddy:latest
    # check for errors
    if [ $? -ne 0 ]; then
        echo "Failed to pull caddy:latest Docker image. Please check your Docker setup and network connection."
        exit 1
    fi
else
    echo "caddy docker image present"
fi

#check that mkpasswd is present for generating password hash for ironstack user.
MKPASSWDTEST=$(mkpasswd --help > /dev/null 2>&1; echo $?)
if [ $MKPASSWDTEST -ne 0 ]; then
    echo "mkpasswd is not installed. Attempting to install mkpasswd..."
    if [ -f /etc/debian_version ]; then
        sudo apt-get update && sudo apt-get install -y whois mkpasswd
    elif [ -f /etc/redhat-release ]; then
        sudo yum install -y whois mkpasswd
    else
        echo "Unsupported Linux distribution. Please install mkpasswd manually."
        exit 1
    fi
else
    echo "mkpasswd is already present"
fi