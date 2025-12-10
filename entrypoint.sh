#!/bin/sh

set -e

# Initialize repo only if not already initialized
if [ ! -f /data/ipfs/config ]; then
  echo "Initializing new IPFS repo..."
  ipfs init --empty-repo
fi

echo "Disabling AutoConf for private network..."
ipfs config --json AutoConf.Enabled false

echo "Starting IPFS daemon..."
exec ipfs daemon --migrate=true

