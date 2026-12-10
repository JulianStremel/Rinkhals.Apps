#!/bin/sh

# Runs in the armv7 / uclibc image, as the auto-bump workflow does, see README.md:
#   docker run --rm --privileged multiarch/qemu-user-static --reset -p yes
#   docker run --rm --platform linux/arm/v7 -v ./build/cache/pip:/root/.cache/pip -v ./apps:/apps ghcr.io/jbatonnet/armv7-uclibc:rinkhals sh /apps/mobileraker/get-packages.sh


cd /apps/mobileraker

echo "Removing old packages..."
rm -rf lib

echo "Creating temporary venv..."
python -m venv .
. bin/activate

echo "Installing Mobileraker companion requirements..."
# Pillow 13 fails to link on this uclibc image ("cannot find -lm"), stay on 11.x
python -m pip install -r mobileraker/scripts/mobileraker-requirements.txt "pillow<12"

echo "Cleaning up..."
rm -rf bin
rm -rf include
rm -rf lib/python3.*/site-packages/_distutils_hack
rm -rf lib/python3.*/site-packages/pip
rm -rf lib/python3.*/site-packages/pip*
rm -rf lib/python3.*/site-packages/pkg_resources
rm -rf lib/python3.*/site-packages/setuptools
rm -rf lib/python3.*/site-packages/setuptools*
rm -f lib/python3.*/site-packages/distutils-precedence.pth
rm -f pyvenv.cfg
find lib/python3.* -name '*.pyc' -type f | xargs rm
