#!/usr/bin/env bash
set -Eeuo pipefail

. /etc/os-release  # Sets VERSION_ID to 20.04 or 22.04

# Install packages from apt.txt and apt.$VERSION_ID.txt
apt update
apt install -y --no-install-recommends 
# NOTE: echo between both files to ensure there is a newline and no 2 package names get "joined"
(cat ./apt.txt; echo; cat ./apt."$VERSION_ID".txt) | xargs -r apt-get install -y --no-install-recommends

# Install packages from requirements.txt and requirements.$VERSION_ID.txt
pip3 install --no-cache-dir -r ./requirements.txt -r ./requirements."$VERSION_ID".txt