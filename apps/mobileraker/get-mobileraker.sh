#!/bin/sh

# Runs in the Rinkhals build image, as the auto-bump workflow does, see README.md:
#   docker run --rm -v ./apps:/apps ghcr.io/rinkhals-community/rinkhals/build sh /apps/mobileraker/get-mobileraker.sh

set -e

mkdir -p /work
cd /work


MOBILERAKER_VERSION=80020960ed11e7e6d394cee4fe1ba4a5c89f5c12
MOBILERAKER_DIRECTORY=${MOBILERAKER_DIRECTORY:-/apps/mobileraker}


# Mobileraker companion
echo "Downloading Mobileraker companion..."

rm -rf mobileraker
git clone --filter=blob:none --no-checkout https://github.com/Clon1998/mobileraker_companion.git mobileraker
git -C mobileraker checkout -q ${MOBILERAKER_VERSION}

# There is no git on the printer: keep what "git describe" says now, the git
# stand-in in tools/ gives it to the companion
git -C mobileraker describe --always --tags --long > $MOBILERAKER_DIRECTORY/mobileraker.version

mkdir -p $MOBILERAKER_DIRECTORY/mobileraker
rm -rf $MOBILERAKER_DIRECTORY/mobileraker/*
git -C mobileraker archive ${MOBILERAKER_VERSION} | tar -x -C $MOBILERAKER_DIRECTORY/mobileraker

# Only keep what is needed on the printer
cd $MOBILERAKER_DIRECTORY/mobileraker
rm -rf assets docs installer tests conftest.py Dockerfile .github .gitignore .dockerignore
