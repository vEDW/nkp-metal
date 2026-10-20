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

#check if bundle-path file exists
if [[ ! -f "./bundle-path" ]]; then
    echo "bundle-path file not found. Proceeding with default nkp path."
    NKPCLIPATH=$(which nkp | xargs dirname)
    #check if nkp cli is installed
    if [ $? -ne 0 ]; then
        echo "nkp command not found. Please install nkp first."
        exit 1
    fi
else
    BUNDLEPATH=$(cat ./bundle-path)
    echo "Using bundle path: $BUNDLEPATH"
    NKPCLIPATH=$BUNDLEPATH"/cli"
fi    

echo
echo "Checking nkp cli version..."
echo 

# Get the installed version of nkp
NKPVER=$($NKPCLIPATH/nkp version |grep nkp |awk '{print $2}')
#verify nkp cli is 2.19.x or higher.
NKPVERMID=$(echo $NKPVER | awk -F. '{print $2}')
if [[ $NKPVERMID -lt 19 ]]; then
    echo "nkp cli version is $NKPVER. Please install nkp cli version 2.19.x or higher."
    exit 1
fi

#select NKP Management Cluster kubeconfig context
CONTEXTS=$(kubectl config get-contexts --output=name)
echo
echo "Select management cluster or CTRL-C to quit"
select CONTEXT in $CONTEXTS; do 
    echo "you selected cluster context : ${CONTEXT}"
    echo 
    CLUSTERCTX="${CONTEXT}"
    break
done

kubectl config use-context $CLUSTERCTX

#check if this is a NKP Management cluster
KOMANDERCRD=$(kubectl  api-resources |grep cluster.x-k8s.io)
if [[ -z "$KOMANDERCRD" ]]; then
    echo "This is not a NKP Management Cluster. Please select a valid management cluster."
    exit 1
fi

#verify that file is not present before creating it.
if [[ -f "./bootstrap_token.conf" ]]; then
    echo "bootstrap_token.conf file already exists. Please remove it before proceeding if you want to recreate it."
    exit 1
fi

#generate bootstrap token
$NKPCLIPATH/nkp create bootstrap-token > bootstrap_token.conf
#check for errors
if [ $? -ne 0 ]; then
    echo "Failed to create bootstrap token. Please check your NKP CLI setup and cluster connection."
    exit 1
fi

