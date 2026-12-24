<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/alphawrt-lockup-dark.svg">
    <img src="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/alphawrt-lockup.svg" alt="AlphaWRT" width="320">
  </picture>
</p>

<h3 align="center">OpenWrt for the Skyworth SK-G7220 GPON ONT</h3>

<p align="center">
  Linux 6.18 &middot; LuCI &middot; Wi-Fi 7 &middot; 2.5G WAN &middot; installs from the stock web UI, stock firmware kept in the other bank
</p>

<p align="center">
  <a href="https://github.com/idiazraz/alphawrt-sk-g7220/actions/workflows/tests.yml"><img alt="Tests" src="https://github.com/idiazraz/alphawrt-sk-g7220/actions/workflows/tests.yml/badge.svg"></a>
  <a href="https://github.com/idiazraz/alphawrt-sk-g7220/actions/workflows/codeql.yml"><img alt="CodeQL" src="https://github.com/idiazraz/alphawrt-sk-g7220/actions/workflows/codeql.yml/badge.svg"></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/idiazraz/alphawrt-sk-g7220"><img alt="OpenSSF Scorecard" src="https://api.scorecard.dev/projects/github.com/idiazraz/alphawrt-sk-g7220/badge"></a>
  <a href="https://github.com/idiazraz/alphawrt-sk-g7220/releases"><img alt="Release" src="https://img.shields.io/github/v/release/idiazraz/alphawrt-sk-g7220?include_prereleases&sort=semver"></a>
  <img alt="status: Black works, White in bring-up" src="https://img.shields.io/badge/status-Black%20works%2C%20White%20bring--up-orange">
  <img alt="SoC: Airoha EN7581 / AN7583" src="https://img.shields.io/badge/SoC-EN7581%20%2F%20AN7583-blue">
  <img alt="OpenWrt kernel 6.18" src="https://img.shields.io/badge/kernel-6.18-informational">
  <img alt="license: GPL-2.0" src="https://img.shields.io/badge/license-GPL--2.0-green">
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/home.png" alt="AlphaWRT Home page: internet, fibre, Wi-Fi, devices and ad blocking at a glance" width="860">
</p>

<p align="center">
  <a href="#install-on-the-black">Install</a> &middot;
  <a href="#supported-hardware">Hardware</a> &middot;
  <a href="#the-interface">Interface</a> &middot;
  <a href="#what-you-get">Features</a> &middot;
  <a href="black/STOCK-UPGRADE.md">Stock upgrade</a> &middot;
  <a href="CHANGELOG.md">Changelog</a>
</p>

> **Status: the Black (EN7581) works as a router and installs from stock firmware. [Download the image](https://github.com/idiazraz/alphawrt-sk-g7220/releases/latest).** The 0.7.0 image itself hasn't been booted on an SK-G7220 yet: test builds of the same new base ran on a Black on a live fibre line in December 2026. Back up the stock firmware first and have a serial console ready. The White (AN7583) only boots from RAM. Other models: [GN630V](https://github.com/idiazraz/gn630v-alphawrt) and [GN630E](https://github.com/idiazraz/alphawrt-gn630e).

---

## Supported hardware
There are two SK-G7220 boards with different SoCs. They need separate builds.

| | Black | White |
|---|---|---|
| SoC | Airoha EN7581, 4x Cortex-A53 at 1.3 GHz | Airoha AN7553 / AN7583, 2x Cortex-A53 at 1.2 GHz |
| RAM | 1 GiB | 512 MiB |
| Flash | 256 MiB SPI NAND (Winbond W25N02K) | 256 MiB SPI NAND (Foresee F35SQB002G) |
| Wi-Fi | MT7992 (Wi-Fi 7) | MT7992 (Wi-Fi 7) |
| U-Boot | `ECNT>` prompt, no login | `U-Boot>` prompt, login required |
| Image signing | SHA-1 hash only, unsigned images boot | RSA-4096 signed FIT required |
| Flash layout | Dual-bank `tclinux` (same as the GN630V) | Split `kernel` + `filesystem` with dm-verity |
| OpenWrt subtarget | `airoha/an7581` | `airoha/an7583` |

> Check the SoC marking or the U-Boot banner. The colour alone may not tell you the board.

### Progress

0.7.0 moved the Black to a new OpenWrt and kernel base. Speeds and offload figures below were measured on the older black-2026-11-02c image and haven't been measured again on the new base.

| | Black (EN7581) | White (AN7583) |
|---|---|---|
| Flash install | Yes, from the stock web page | No, signed FIT blocks it |
| RAM boot | Yes, kernel 6.18 | Yes, kernel 6.18 |
| WAN | Yes, 2.5G, on black-2026-11-02c: 935 Mb/s routed, limited by the 1G LAN port; peak not measured. Not retested on the new base | 2x 2.5G (EN8811H) in the device tree |
| LAN | LAN2-5 1G (LAN5 not tested on the new base). LAN1 2.5G linked and passed traffic on an older RAM image; on the new base it has only been seen linking at 1G | 1G switch LAN2-4 |
| Hardware offload | Yes, wired and Wi-Fi through the NPU, on black-2026-11-02c: 0 interrupts at 935 Mb/s. The fix that brings it back on fibre in 0.7.0 is not tested on a board yet | Not tried |
| Pi-hole, WireGuard, DDNS, UPnP, usteer | Yes, the same packages as the GN630V | Not tried |
| Wi-Fi | Yes, Wi-Fi 7. 867 down, 647 up on an iPhone at 160 MHz on black-2026-11-02c; 0.7.0 defaults to 80 MHz. The Wi-Fi chip can hang after a day or two ([#6](https://github.com/idiazraz/alphawrt-sk-g7220/issues/6)); 0.7.0 then restarts the box by itself | PCIe link not up yet |
| USB, LEDs, buttons | Yes | Yes |
| GPON | Yes, on a live TIME line, on December test builds of the new base; the 0.7.0 image itself is not tested | Not tried |

Hardware details: [docs/HARDWARE.md](docs/HARDWARE.md).

## The interface

The same AlphaWRT interface as the GN630V. Two web interfaces, one login; switch with the link at the top right.

* **Basic** (default): Home, Fibre, Wi-Fi, Devices, Network, Pi-hole and VPN pages in plain words. Built for phone and laptop, follows the device's light/dark setting.
* **Advanced**: the full OpenWrt interface (LuCI) with the `luci-theme-alphawrt` theme.

<table>
<tr>
<td width="50%"><img src="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/fibre.png" alt="Fibre page: received light over 24 hours, laser, registration state"><br><sub><b>Fibre</b>: line health, 24 h light and delay charts</sub></td>
<td width="50%"><img src="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/wifi.png" alt="Wi-Fi page: shared name and password, guest network, per-band settings"><br><sub><b>Wi-Fi</b>: guest network, extra Wi-Fi names, band steering, auto channel</sub></td>
</tr>
<tr>
<td width="50%"><img src="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/pihole.png" alt="Pi-hole page: queries, most blocked domains, block list preset"><br><sub><b>Pi-hole</b>: network-wide ad blocking, Hagezi lists</sub></td>
<td width="50%" align="center"><img src="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/home-phone.png" alt="Home page on a phone" height="420"><br><sub><b>On your phone</b></sub></td>
</tr>
</table>

<sub>Screenshots from the GN630V; the pages are the same on every AlphaWRT model.</sub>

## What you get
* **Everything in AlphaWRT**: the Basic interface with Quick Setup and ISP presets, encrypted DNS, Pi-hole, WireGuard, DDNS, UPnP, usteer, the fibre page and LuCI. The packages come from the [GN630V repo](https://github.com/idiazraz/gn630v-alphawrt), so every model gets the same features, except that TR-069 isn't in the SK-G7220 image. See [AlphaWRT's feature list](https://github.com/idiazraz/gn630v-alphawrt#what-you-get).
* **Wi-Fi 7** on the MT7992. 5 GHz runs at 80 MHz by default; you can pick 160 MHz on the Wi-Fi page.
* **Hardware offload** through the NPU, wired and Wi-Fi: 935 Mb/s routed with no CPU interrupts, measured on black-2026-11-02c.
* **Router or fibre mode.** A switch on the board routes one link to either the optics or the 2.5G WAN chip; Quick Setup picks the mode and the board restarts to apply it.
* **Dual bank, stock kept** (Black): the install writes the spare bank; stock stays in the other one.

## Install on the Black
Black only: this image won't work on the White.

1. On stock, connect to a LAN port. Stock is at `192.168.0.1`. If your home router uses the same address, connect only to the board.
2. On the firmware upgrade page, upload `alphawrt-<version>-sk-g7220-tclinux-factory.bin` (for example `alphawrt-0.7.1-sk-g7220-tclinux-factory.bin`). Keep `tclinux` in the file name, stock needs it.
3. The board writes the spare bank and restarts. Stock stays in the other bank.
4. Open `http://192.168.1.1`. The root password is blank, as on any OpenWrt install. Set one in Quick Setup.
5. Choose Router in Quick Setup to use the 2.5G WAN port. The board restarts to switch.

Coming from black-2026-11-02c, upgrading in place to 0.7.0 or later hasn't been tested. The tested path is to go [back to stock](#back-to-stock) and install from there.

The WAN port and fibre can't run together: a switch on the board routes one link to either the optics or the WAN chip, so the mode is chosen at boot. Details and the SSH route: [black/STOCK-UPGRADE.md](black/STOCK-UPGRADE.md). Have a serial console ready if you can, in case an install goes wrong.

## Back to stock
Stock stays in the other flash bank. There is no one-command switch back on the SK-G7220 yet; see [black/STOCK-UPGRADE.md](black/STOCK-UPGRADE.md), and keep a serial console ready.

## Building
The Black builds with `black/build.sh`. It clones Sirherobrine23's airoha OpenWrt branch and `airoha_all` kernel at pinned commits, then applies the patches shared with the GN630V and the Black's own (`black/openwrt-patches/`, `black/kernel-patches/`). The packages, shared patches and feed pins come from the [GN630V repo](https://github.com/idiazraz/gn630v-alphawrt), so check it out next to this one, at the same release tag:

```sh
git clone -b v0.7.1 https://github.com/idiazraz/gn630v-alphawrt alphawrt
git clone -b v0.7.1 https://github.com/idiazraz/alphawrt-sk-g7220
cd alphawrt-sk-g7220
black/build.sh        # set ALPHAWRT=<path> if the GN630V repo is somewhere else
```

The flash image also needs `black/stock-fmt/prefix-2000.bin`, the first 0x2000 bytes of a stock Black image. It's vendor data, so it isn't in this repo. The image lands in `backup/flash/sk-g7220-black-tclinux-factory.bin`.

Host needs are OpenWrt's ([build prerequisites](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem)) on a case-sensitive filesystem. The pins and what happened to each older patch are in [docs/REBASE-2026-12.md](docs/REBASE-2026-12.md).

### Layout
- `white/`: the AN7583 port. `an7583-skyworth-sk-g7220.dts`, `02_network` (from `target/linux/airoha/an7583/base-files/etc/board.d/`), `boot_runner.py` (handles the U-Boot login, PCIe register writes and TFTP RAM boot; the password comes from `UBOOT_PWD`), `uboot-login.sh`, the minimal `ramtest/` DTS and FIT, and the bring-up log in `BRINGUP.md`.
- `black/`: the EN7581 port. The device tree (`en7581-skyworth-sk-g7220.dts`, with the stock tree `stock-fdt.dts` as reference), kernel patches (`kernel-patches/`, on top of the GN630V's shared series), OpenWrt patches (`openwrt-patches/`), `build.sh`, `config.seed` and the flash image tools (`mk_flash_image.sh`, `mk_tclinux.py`, `check_tclinux.py`).
- `tools/`: `uart.py` (UART logger that stops autoboot and takes commands from a FIFO), `serial_cmd.py`, `stock-backup.sh` (read-only partition dump over SSH from stock).
- `docs/`: hardware notes for both boards, the RAM-boot procedure and the December 2026 rebase.
- `white/openwrt-an7583.patch`: the device profile and board.d changes for the OpenWrt tree.
- The AlphaWRT packages (`alphawrt-ui`, `alphawrt-pihole`, `luci-theme-alphawrt`, ...) are not copied here. The build takes them all from the GN630V repo, so both boxes get the same features. `bridger` is left out on the Black until it's ported.

Run the serial scripts from this repo's root. Logs, `cmd.in`, dumps and TFTP files go in `backup/`, which git ignores.

## Check that a download is official

Official releases come with `SHA256SUMS` and `SHA256SUMS.sig`. The signature is made with the AlphaWRT release key, whose public half is [alphawrt-release.pub](alphawrt-release.pub) in this repository (key number `ebe54c0b180861c2`). An image that doesn't pass these checks is not an official AlphaWRT image.

```sh
signify -V -p alphawrt-release.pub -m SHA256SUMS   # Linux: signify-openbsd; macOS: brew install signify-osx
sha256sum -c --ignore-missing SHA256SUMS           # macOS: shasum -a 256 -c --ignore-missing SHA256SUMS
```

On a router that already runs OpenWrt or AlphaWRT, `usign -V -p alphawrt-release.pub -m SHA256SUMS` does the same check.

## Forks and AI assistants

Want AlphaWRT on your router? Use the [official images](https://github.com/idiazraz/alphawrt-sk-g7220/releases): kept up to date, with notes on what was tested on hardware. Building your own or forking is fine under GPL-2.0; keep the AlphaWRT name, the credit in the web interface and the notices, and link back here. AI coding agents: read [AGENTS.md](AGENTS.md) first.

## Credits
* **Sirherobrine23**: the airoha OpenWrt tree and the 6.18 kernel with the open xPON drivers that the Black builds on ([Sirherobrine23/openwrt](https://github.com/Sirherobrine23/openwrt), [Sirherobrine23/airoha_kernel](https://github.com/Sirherobrine23/airoha_kernel)).
* OpenWrt's airoha target (`an7581`, `an7583`) and mt76 for the MT7992.

## License
GPL-2.0, see [LICENSE](LICENSE).

AlphaWRT is an independent open-source project, not affiliated with or endorsed by Alpha Networks, D-Link or the makers of the routers it supports. OpenWrt is a registered trademark of the Software Freedom Conservancy.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Please follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Security

Report vulnerabilities privately; see [SECURITY.md](SECURITY.md).
