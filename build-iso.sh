#!/bin/bash
# FiroozehOS ISO builder. Run on Debian 13: sudo bash build-iso.sh
set -e
[ "$(id -u)" = 0 ] || { echo "Run with sudo"; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -f "$HERE/firoozeh-os.html" ] || { echo "Put firoozeh-os.html next to this script"; exit 1; }

apt update
apt install -y live-build
mkdir -p /root/firoozeh && cd /root/firoozeh
lb clean --purge >/dev/null 2>&1 || true
lb config --distribution trixie --debian-installer live

C=config/includes.chroot
mkdir -p config/package-lists $C/opt/firoozeh $C/etc/xdg/openbox $C/etc/lightdm/lightdm.conf.d $C/etc/default/grub.d
cp "$HERE/firoozeh-os.html" $C/opt/firoozeh/

echo "xorg openbox lightdm chromium fonts-noto-core fonts-noto-cjk os-prober sudo" > config/package-lists/os.list.chroot
echo "chromium --kiosk --no-first-run --password-store=basic file:///opt/firoozeh/firoozeh-os.html &" > $C/etc/xdg/openbox/autostart
printf '[Seat:*]\nautologin-user=user\nautologin-session=openbox\n' > $C/etc/lightdm/lightdm.conf.d/50-auto.conf
echo "GRUB_DISABLE_OS_PROBER=false" > $C/etc/default/grub.d/os-prober.cfg

lb build
cp ./*.iso "$HERE/firoozeh-os.iso"
echo "Done: $HERE/firoozeh-os.iso"
