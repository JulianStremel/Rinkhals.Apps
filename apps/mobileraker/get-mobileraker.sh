#!/bin/sh

# From a Windows machine:
#   <cd to this git repo root>
#   docker run --rm -it -v .\apps:/apps ghcr.io/rinkhals-community/rinkhals/build /apps/mobileraker/get-mobileraker.sh

set -e

mkdir -p /work
cd /work


MOBILERAKER_VERSION=80020960ed11e7e6d394cee4fe1ba4a5c89f5c12
MOBILERAKER_DIRECTORY=${MOBILERAKER_DIRECTORY:-/apps/mobileraker}


# Mobileraker companion
echo "Downloading Mobileraker companion..."

rm -rf mobileraker mobileraker.zip
wget -O mobileraker.zip https://github.com/Clon1998/mobileraker_companion/archive/${MOBILERAKER_VERSION}.zip
unzip -q -d mobileraker mobileraker.zip

mkdir -p $MOBILERAKER_DIRECTORY/mobileraker
rm -rf $MOBILERAKER_DIRECTORY/mobileraker/*
cp -pr /work/mobileraker/*/* $MOBILERAKER_DIRECTORY/mobileraker

# Only keep what is needed on the printer
cd $MOBILERAKER_DIRECTORY/mobileraker
rm -rf assets docs installer tests conftest.py Dockerfile
