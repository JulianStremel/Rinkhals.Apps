#!/bin/sh

# All dependencies are pure Python (Pillow is optional and left out, the
# companion then forwards webcam snapshots as they are), so they can be
# fetched on any machine with Python 3.11, the version Rinkhals ships.
#
# From a Windows machine:
#   <cd to this git repo root>
#   docker run --rm -it -v .\apps:/apps ghcr.io/rinkhals-community/rinkhals/build /apps/mobileraker/get-packages.sh

set -e

MOBILERAKER_DIRECTORY=${MOBILERAKER_DIRECTORY:-/apps/mobileraker}
PYTHON=${PYTHON:-python3.11}

cd $MOBILERAKER_DIRECTORY

echo "Removing old packages..."
rm -rf lib

echo "Installing Mobileraker companion requirements..."
grep -v -i '^pillow' mobileraker/scripts/mobileraker-requirements.txt > /tmp/mobileraker-requirements.txt

# Build from source where a package has optional C speedups, they are removed
# below so that the pure Python fallbacks are used on the printer
$PYTHON -m pip install --no-compile --no-binary websockets,charset-normalizer \
    --target lib/python3.11/site-packages -r /tmp/mobileraker-requirements.txt

echo "Cleaning up..."
find lib -name '*.so' -type f -delete
find lib -name '__pycache__' -type d -prune -exec rm -rf {} +
find lib -name '*.pyc' -type f -delete
rm -rf lib/python3.11/site-packages/bin
