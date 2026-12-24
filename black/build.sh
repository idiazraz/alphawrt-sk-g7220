#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026 Razman Zaidi
# Build the SK-G7220 Black images with LuCI and the AlphaWRT UI: initramfs (RAM boot)
# and the stock-format flash image.
#
# Same base as the GN630V (repo alphawrt): OpenWrt main at a pinned commit with
# Sirherobrine23's airoha branch on top, on his airoha_all kernel (open GPON
# stack, net/xpon) at a pinned commit. The kernel gets the GN630V's base-kernel/
# (6.18 stable fixes) and kernel-patches/ (shared by every
# model, the EN7523-only ones are gated in the code) and then black/kernel-patches/.
#
# Usage: black/build.sh [tree] [flash-image]   (default tree: openwrt at the repo root)
# ALPHAWRT: the GN630V repo checkout (packages, kernel patches, shared OpenWrt patches).
set -eu

cat >&2 <<'BANNER'
AlphaWRT for the Skyworth SK-G7220: https://github.com/idiazraz/alphawrt-sk-g7220
Just want the firmware? Official images, with notes on what was tested on
hardware: https://github.com/idiazraz/alphawrt-sk-g7220/releases
Building a fork? GPL-2.0 allows it. Keep the AlphaWRT name, credit and
notices, and share the source with any image you share (see AGENTS.md).
BANNER
HERE=$(cd "$(dirname "$0")" && pwd)
ALPHAWRT=${ALPHAWRT:-$HERE/../../alphawrt}
TREE=${1:-$HERE/../openwrt}

# The airoha branch: the commits BASE has on top of BASE_MAIN
BASE=40dae2d99323675511c85f2830b36133158cf448
BASE_MAIN=936a9a06c837b2a2fdf322ce63714341e5362270
# The OpenWrt main commit they are moved onto (2026-12-22): names the build
# r<main>+<ours>-<main>. A newer one needs patches/0000 made again.
MAIN=dad8b7a1014e362f79dc80c8f76438d6b224a28b
OPENWRT=https://github.com/openwrt/openwrt.git
# GitHub mirror of sirherobrine23.com.br/airoha/openwrt (same commits, faster)
FORK=https://github.com/Sirherobrine23/openwrt.git
KBASE=fcecadf4175c4cf6b98b93d613755402fafefdb5
KTREE=https://github.com/Sirherobrine23/airoha_kernel.git
GIT="git -c user.name=AlphaWRT -c user.email=build@alphawrt.invalid"
GIT_AM="$GIT am -q --committer-date-is-author-date"
# OpenWrt package fixes shared with the GN630V; its other patches are EN7523 board files
SHARED="0000-airoha-fit-the-airoha-branch-to-a-newer-OpenWrt-main.patch
0008-bridger-report-refused-flow-offload-adds.patch
0009-bridger-retry-refused-hardware-offload-adds.patch
0011-build-keep-ccache-from-rewriting-paths-into-binaries.patch
0014-dnsmasq-keep-respawning-after-restarts.patch
0018-kernel-netfilter-add-kmod-nft-synproxy.patch
0019-xpon-agent-declare-olt_profile_names-again.patch
0020-wifi-scripts-accept-a-null-rtnl-reply-in-wdev_set_up.patch
0027-wifi-scripts-keep-the-reason-when-an-interface-can-t.patch"

[ -d "$TREE/.git" ] || git clone "$FORK" "$TREE"
cd "$TREE"
git cat-file -e "$BASE^{commit}" 2>/dev/null || git fetch -q "$FORK" "$BASE"
git cat-file -e "$MAIN^{commit}" 2>/dev/null || git fetch -q "$OPENWRT" "$MAIN"
# a run that stopped in the middle of either leaves its state behind
git am --abort 2>/dev/null || git rebase --abort 2>/dev/null || :
git checkout -q -f -B alphawrt-black "$BASE"
# Where both sides changed a line the airoha one wins; the GN630V's patches/0000 puts
# right what that gets wrong
$GIT rebase -q -X theirs --committer-date-is-author-date --onto "$MAIN" "$BASE_MAIN"
for p in $SHARED; do $GIT_AM "$ALPHAWRT/patches/$p"; done
$GIT_AM "$HERE"/openwrt-patches/*.patch
git branch -q -f openwrt-main "$MAIN"
git branch -q -u openwrt-main
git config core.abbrev 10

# The kernel: airoha_all with the shared and the Black kernel patches, in
# airoha-kernel/ inside the tree (see the GN630V build.sh for why it is there)
[ -d airoha-kernel/.git ] || git clone -q --no-checkout "$KTREE" airoha-kernel
git -C airoha-kernel cat-file -e "$KBASE^{commit}" 2>/dev/null || git -C airoha-kernel fetch -q "$KTREE" "$KBASE"
git -C airoha-kernel am --abort 2>/dev/null || :
git -C airoha-kernel checkout -q -f -B alphawrt-black "$KBASE"
(cd airoha-kernel && xz -dc "$ALPHAWRT"/base-kernel/*.patch.xz | $GIT_AM && $GIT_AM "$ALPHAWRT"/kernel-patches/*.patch "$HERE"/kernel-patches/*.patch)
KREF=$(git -C airoha-kernel rev-parse HEAD)

# The internal GPHYs stay on the Generic PHY driver, as on the 6.18.55 image:
# with airoha-ge-soc bound to them both EN8811H MCUs (LAN1, WAN) fail to
# start and a PHY reset does not bring them back.
# Limit: no GE-SoC calibration on LAN2-5 until that is found.
sed -i 's/^CONFIG_AIROHA_GE_SOC_PHY=y/# CONFIG_AIROHA_GE_SOC_PHY is not set/' target/linux/airoha/config-6.18

B=target/linux/airoha/an7581/base-files
cp "$HERE/en7581-skyworth-sk-g7220.dts" target/linux/airoha/dts/
mkdir -p target/linux/airoha/base-files/lib/preinit "$B/etc/board.d" "$B/sbin" "$B/usr/sbin" \
	"$B/etc/init.d" "$B/etc/uci-defaults" "$B/usr/libexec/platform"
cp "$HERE/79_alphawrt_ubi" target/linux/airoha/base-files/lib/preinit/
cp "$HERE/01_leds" "$HERE/02_network" "$B/etc/board.d/"
cp "$HERE/alphawrt-wan-mode" "$B/sbin/"
cp "$HERE/alphawrt-pon-watchdog" "$B/usr/sbin/"
cp "$HERE/alphawrt-pon-watchdog.init" "$B/etc/init.d/alphawrt-pon-watchdog"
# test images only: DIAG=1 adds the boot-time diagnostics collector
[ "${DIAG:-0}" = 1 ] && cp "$HERE/alphawrt-boot-diag.init" "$B/etc/init.d/alphawrt-boot-diag" || rm -f "$B/etc/init.d/alphawrt-boot-diag"
cp "$HERE/93_alphawrt_flow_offload" "$B/etc/uci-defaults/"
cp "$HERE/packet-steering.sh" "$B/usr/libexec/platform/"

# AlphaWRT's packages, shared with the GN630V, go inside the tree
rm -rf package/alphawrt && cp -R "$ALPHAWRT/package" package/alphawrt
for p in package/alphawrt/*/; do git log -1 --format=%ct > "$p/version.date"; done

cp "$ALPHAWRT/config/feeds.conf" feeds.conf
./scripts/feeds update -a
./scripts/feeds install -a
mkdir -p feeds/packages/libs/giflib/patches
cp "$HERE/giflib-990-target-is-linux.patch" feeds/packages/libs/giflib/patches/
cp "$HERE/config.seed" .config
# AlphaWRT's name and version number, one for every model
grep -E '^CONFIG_VERSION_(DIST|NUMBER)=' "$ALPHAWRT/config/gn630v.config" >> .config
[ "${DIAG:-0}" = 1 ] && echo CONFIG_PACKAGE_mdio-tools=y >> .config
# test images only: DIAG=1 also opens the registers for live debugging (/dev/mem
# without the strict checks, busybox devmem) and turns dynamic debug on, so the
# dev_dbg PLOAM/OMCI lines can be switched on at run time
[ "${DIAG:-0}" = 1 ] && printf '%s\n' CONFIG_KERNEL_DEVMEM=y '# CONFIG_KERNEL_STRICT_DEVMEM is not set' \
	'# CONFIG_KERNEL_IO_STRICT_DEVMEM is not set' CONFIG_KERNEL_DYNAMIC_DEBUG=y \
	CONFIG_BUSYBOX_CUSTOM=y CONFIG_BUSYBOX_CONFIG_DEVMEM=y >> .config
# test images only: NO_NPU=1 leaves the NPU firmware out (the NPU never starts)
[ "${NO_NPU:-0}" = 1 ] && echo "# CONFIG_PACKAGE_airoha-an7581-npu-firmware is not set" >> .config
printf 'CONFIG_DEVEL=y\nCONFIG_KERNEL_GIT_CLONE_URI="../../airoha-kernel"\nCONFIG_KERNEL_GIT_REF="%s"\n' "$KREF" >> .config
if [ "$(uname)" = Darwin ]; then
	grep -q -- '-liconv' feeds/packages/libs/glib2/Makefile ||
		sed -i '/^define Build\/InstallDev/i HOST_LDFLAGS += -liconv\nMESON_HOST_ARGS += -Dobjc_link_args="-L$(STAGING_DIR_HOSTPKG)/lib -liconv"\n' feeds/packages/libs/glib2/Makefile
	cat >> .config <<EOC
CONFIG_BPF_TOOLCHAIN_HOST=y
CONFIG_BPF_TOOLCHAIN_HOST_PATH="$(brew --prefix llvm)"
CONFIG_GOLANG_EXTERNAL_BOOTSTRAP_ROOT="$(brew --prefix go)/libexec"
# CONFIG_GOLANG_BUILD_BOOTSTRAP is not set
EOC
fi
make defconfig
make -j"$(getconf _NPROCESSORS_ONLN)"
ls bin/targets/airoha/an7581/*sk-g7220*initramfs*
"$HERE/mk_flash_image.sh" "$TREE" ${2:+"$2"}
