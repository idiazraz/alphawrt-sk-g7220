#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 Razman Zaidi
# Build the SK-G7220 Black images with LuCI and the AlphaWRT UI: initramfs (RAM boot)
# and the stock-format flash image.
# Usage: black/build.sh [tree] [flash-image]   (default tree: openwrt at the repo root)
# Needs the GNU tools from AlphaWRT's env.sh on PATH on macOS.
set -e

cat >&2 <<'BANNER'
AlphaWRT for the Skyworth SK-G7220: https://github.com/idiazraz/alphawrt-sk-g7220
Just want the firmware? Official images, tested on hardware: https://github.com/idiazraz/alphawrt-sk-g7220/releases
Building a fork? GPL-2.0 allows it. Keep the AlphaWRT name, credit and
notices, and share the source with any image you share (see AGENTS.md).
BANNER
HERE=$(cd "$(dirname "$0")" && pwd)
ALPHAWRT_PKGS=${ALPHAWRT_PKGS:-$HERE/../../alphawrt/package}
TREE=${1:-$HERE/../openwrt}
# Sirherobrine23's openwrt branch "airoha" (kernel 6.18 xPON drivers); the Black's tree is this plus openwrt-tree.patch
FORK=https://github.com/Sirherobrine23/openwrt.git
REV=f9bc9c77798104939f0de9c9208276fae97bd153   # his "airoha: sync config and kernel configs"; 4efad26d54 was force-pushed away

if [ ! -d "$TREE/.git" ]; then
	git clone --filter=blob:none "$FORK" "$TREE"
	git -C "$TREE" checkout -b alphawrt-black "$REV"
	git -C "$TREE" apply "$HERE/openwrt-tree.patch"
fi
# OpenWrt package fixes shared with the other models; skipped when already in the tree
for p in "$HERE/../../alphawrt/patches/0044-dnsmasq-keep-respawning-after-restarts.patch"; do
	git -C "$TREE" apply --reverse --check "$p" 2>/dev/null || git -C "$TREE" apply "$p"
done
cp "$HERE/en7581-skyworth-sk-g7220.dts" "$TREE/target/linux/airoha/dts/"
mkdir -p "$TREE/target/linux/airoha/patches-6.18"
if [ -d "$HERE/patches" ]; then
	cp "$HERE/patches/"*.patch "$TREE/target/linux/airoha/patches-6.18/"
fi
mkdir -p "$TREE/target/linux/airoha/base-files/lib/preinit"
cp "$HERE/79_alphawrt_ubi" "$TREE/target/linux/airoha/base-files/lib/preinit/"
mkdir -p "$TREE/target/linux/airoha/an7581/base-files/etc/board.d"
cp "$HERE/01_leds" "$HERE/02_network" "$TREE/target/linux/airoha/an7581/base-files/etc/board.d/"
mkdir -p "$TREE/target/linux/airoha/an7581/base-files/sbin"
cp "$HERE/alphawrt-wan-mode" "$TREE/target/linux/airoha/an7581/base-files/sbin/"
mkdir -p "$TREE/target/linux/airoha/an7581/base-files/usr/sbin" "$TREE/target/linux/airoha/an7581/base-files/etc/init.d"
cp "$HERE/alphawrt-pon-watchdog" "$TREE/target/linux/airoha/an7581/base-files/usr/sbin/"
cp "$HERE/alphawrt-pon-watchdog.init" "$TREE/target/linux/airoha/an7581/base-files/etc/init.d/alphawrt-pon-watchdog"
mkdir -p "$TREE/target/linux/airoha/an7581/base-files/etc/uci-defaults"
cp "$HERE/93_alphawrt_flow_offload" "$TREE/target/linux/airoha/an7581/base-files/etc/uci-defaults/"
mkdir -p "$TREE/target/linux/airoha/an7581/base-files/usr/libexec/platform"
cp "$HERE/packet-steering.sh" "$TREE/target/linux/airoha/an7581/base-files/usr/libexec/platform/"

# AlphaWRT UI packages
mkdir -p "$TREE/package/alphawrt"
for p in "$ALPHAWRT_PKGS"/*/; do
	rm -rf "$TREE/package/alphawrt/$(basename "$p")"
	cp -R "$p" "$TREE/package/alphawrt/"
done

cd "$TREE"
cp "$HERE/feeds.conf" feeds.conf   # pinned: the versions the working image was built from
./scripts/feeds update -a
./scripts/feeds install -a
cp "$HERE/giflib-990-target-is-linux.patch" feeds/packages/libs/giflib/patches/
cp "$HERE/config.seed" .config
if [ "$(uname)" = Darwin ]; then
	B=$(brew --prefix)
	grep -q -- '-liconv' feeds/packages/libs/glib2/Makefile ||
		sed -i '/^define Build\/InstallDev/i HOST_LDFLAGS += -liconv\nMESON_HOST_ARGS += -Dobjc_link_args="-L$(STAGING_DIR_HOSTPKG)/lib -liconv"\n' feeds/packages/libs/glib2/Makefile
	cat >> .config <<EOC
CONFIG_BPF_TOOLCHAIN_HOST=y
CONFIG_BPF_TOOLCHAIN_HOST_PATH="$B/opt/llvm"
CONFIG_GOLANG_EXTERNAL_BOOTSTRAP_ROOT="$B/opt/go/libexec"
# CONFIG_GOLANG_BUILD_BOOTSTRAP is not set
EOC
fi
make defconfig
make -j"$(getconf _NPROCESSORS_ONLN)"
ls bin/targets/airoha/an7581/*sk-g7220*initramfs*
"$HERE/mk_flash_image.sh" "$TREE" ${2:+"$2"}
