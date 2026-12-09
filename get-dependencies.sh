#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm virt-manager

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano ! gtk3-mini

# virt-manager hardcodes /usr/share/virt-manager in its launcher and
# prefix=/usr in build.cfg, make both relative to the installed files
# so the application is relocatable instead of checking for the AppImage
sed -i 's|^sys.path.insert(0, "/usr/share/virt-manager")|import os\nsys.path.insert(0, os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "share", "virt-manager"))|' /usr/bin/virt-manager
sed -i 's|self._set_paths_by_prefix(_get_param("prefix", "/usr"))|self._set_paths_by_prefix(os.path.abspath(os.path.join(_srcdir, "..", "..")))|' /usr/share/virt-manager/virtinst/buildconfig.py
# fail the build if upstream changed these lines and a sed above did nothing
grep -q 'os.path.realpath(__file__)' /usr/bin/virt-manager
grep -q '_srcdir, "..", "..")' /usr/share/virt-manager/virtinst/buildconfig.py

# Comment this out if you need an AUR package
#make-aur-package PACKAGENAME

# If the application needs to be manually built that has to be done down here

# if you also have to make nightly releases check for DEVEL_RELEASE = 1
#
# if [ "${DEVEL_RELEASE-}" = 1 ]; then
# 	nightly build steps
# else
# 	regular build steps
# fi

# Note that when building manually, you want to output the version of the
# application to a ~/version file and remove VERSION from make-appimage.sh
