#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q virt-manager | awk '{print $2; exit}') # example command to get version of application here
export ARCH VERSION
export OUTPATH=./dist
export APPNAME=virt-manager
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/256x256/apps/virt-manager.png
export DESKTOP=/usr/share/applications/virt-manager.desktop

export DEPLOY_PYTHON=1
export ALWAYS_SOFTWARE=1

# Deploy dependencies
quick-sharun \
	/usr/bin/virt-manager \
	/usr/share/virt-manager \
	/usr/share/osinfo \
	/usr/share/hwdata \
	/usr/lib/libgtk-3.so* \
	/usr/lib/libvte-2.91.so* \
	/usr/lib/libgtksourceview-4.so* \
	/usr/lib/libgtk-vnc-2.0.so* \
	/usr/lib/libspice-client-gtk-3.0.so* \
	/usr/lib/libvirt-glib-1.0.so* \
	/usr/lib/libosinfo-1.0.so* \
	/usr/lib/python*/site-packages/gi/_gi*.so \
	/usr/lib/python*/site-packages/cairo/_cairo*.so \
	/usr/lib/python*/site-packages/libvirtmod.*.so \
	/usr/lib/python*/site-packages/libxml2mod.*.so

# Additional changes can be done in between here

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the app for 12 seconds, if the test fails due to the app
# having issues running in the CI use --simple-test instead
quick-sharun --test ./dist/*.AppImage
