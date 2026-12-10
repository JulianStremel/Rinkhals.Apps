#!/bin/sh

# From a Windows machine:
#   <cd to this git repo root>
#   docker run --rm -it -v .\apps:/apps ghcr.io/rinkhals-community/rinkhals/build /apps/mobileraker/get-mobileraker.sh

set -e

mkdir -p /work
cd /work


MOBILERAKER_VERSION=e7b58e5db1a2db29e6ccbba6e943c333d881d702
MOBILERAKER_REPO=JulianStremel/mobileraker_companion
MOBILERAKER_DIRECTORY=${MOBILERAKER_DIRECTORY:-/apps/mobileraker}


# Mobileraker companion
echo "Downloading Mobileraker companion..."

rm -rf mobileraker mobileraker.zip
wget -O mobileraker.zip https://github.com/${MOBILERAKER_REPO}/archive/${MOBILERAKER_VERSION}.zip
unzip -q -d mobileraker mobileraker.zip

mkdir -p $MOBILERAKER_DIRECTORY/mobileraker
rm -rf $MOBILERAKER_DIRECTORY/mobileraker/*
cp -pr /work/mobileraker/*/* $MOBILERAKER_DIRECTORY/mobileraker

# Only keep what is needed on the printer
cd $MOBILERAKER_DIRECTORY/mobileraker
rm -rf assets docs installer scripts/install.sh scripts/remove-mobileraker-companion.sh scripts/fix-log-location.sh tests conftest.py Dockerfile

# No git metadata on the printer, the companion reads its version from this file
echo "$(echo $MOBILERAKER_VERSION | cut -c1-8)" > VERSION
