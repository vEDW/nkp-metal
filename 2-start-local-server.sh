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

docker run -d -p 8080:80 -v "$PWD"/hosted:/srv --name nkp-metal-isos caddy caddy file-server --browse
IPADDRESS=$(ip -br a |grep eth0 | awk '{print $3}' |cut -d "/" -f1)
echo "connect via http://$IPADDRESS:8080"