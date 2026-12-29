#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q cursor-cli | awk '{print $2; exit}') # example command to get version of application here
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=https://github.com/user-attachments/assets/260ddefb-a3f1-4e5c-bfff-48fb527a4e48
export DESKTOP=DUMMY
export MAIN_BIN=cursor-agent

# Deploy dependencies
quick-sharun $(find ./AppDir/bin -type f ! -name '*.node' -executable) /usr/bin/bash

# This is hardcoded to look into /usr/bin/ldd and causes a crash on musl systems
# looks like we only need to patch this path away, it seems to work without it
find ./AppDir/bin -maxdepth 1 -type f \
	-exec sed -i -e 's|/usr/bin/ldd|/XXX/YYY/ZZZ|g' {} +

# Turn AppDir into AppImage
quick-sharun --make-appimage
