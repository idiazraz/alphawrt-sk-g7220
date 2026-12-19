# Changelog

Every AlphaWRT release for the Skyworth SK-G7220 Black, newest first, in plain words. The full notes for each release (downloads, what was tested) are on the [releases page](https://github.com/idiazraz/alphawrt-sk-g7220/releases).

The web UI, Pi-hole, Wi-Fi and VPN packages are shared by every AlphaWRT model and come from the [GN630V](https://github.com/idiazraz/gn630v-alphawrt) project. The shared changes the Black carries are listed here too.

How this file is kept:
- Every change a user or tester would notice gets a line under **Unreleased**, in the same commit as the change.
- The groups are **Added**, **Changed**, **Fixed** and **Known issues**. Lines say what the user sees, not how the code does it. A line ends with the GitHub issue it closes, if any.
- At a release, **Unreleased** becomes `## <version> (<date>)`, and the release notes' "What's new" section is copied from it.

## Unreleased

### Added
- **Mesh: more AlphaWRT boxes, one Wi-Fi.** Quick Setup has a new "Mesh access point" mode. Plug the box into your main AlphaWRT box with a cable (on any port, or into another access point, so boxes can be chained), approve it once on the main box's new Mesh page, and it takes the main box's Wi-Fi names, passwords and hotspot block, and keeps them in step within 10 seconds of a change. The main box stays the only router and DHCP server. Access points get their address from the main box, and a computer plugged straight into one can always open it at 192.168.254.1.
- **Mesh page with a live map.** The main box shows your network as a tree: internet, main box, then each access point under the box it's plugged into, with its port, cable speed, online/offline, its Wi-Fi devices and live download and upload for the internet, every box and every device. Boxes asking to join wait there for your approval.
- **Hotspot block on access points too.** In mesh access point mode the hotspot block works on the bridge, so devices on the access point's Wi-Fi and ports can't share their connection on either.
- **Works behind Starlink and other routers that use 192.168.1.x.** When the router this box gets its internet from hands it an address on the box's own network (both on 192.168.1.x), nothing could get out. The box now moves itself to the next free network (192.168.2.1, and so on) by itself, with fixed addresses and port forwards, and says so on Home. Devices pick up new addresses on their own; open the box at its new address.
- **Block hotspot sharing.** A new switch on the Network page stops devices on your Wi-Fi or cables from sharing their connection on, with a phone hotspot or a router of their own. Their own internet keeps working. It works by the hop count (TTL) of the shared traffic, lists which devices tried in the last day, and is off by default. It also blocks a mesh node or router in router mode behind the box; access points and switches are fine. A phone set up to hide its hotspot (changed TTL) can still get through.
- **Signed releases.** Each release now has a `SHA256SUMS.sig` signed with the AlphaWRT release key, so you can check that a download is an official image (see "Check that a download is official" in the README).
- **Project link on every page.** The footer and the login page show an "AlphaWRT is free and open source" line with the GitHub link, so every screenshot points back to the project.
- **Half-bridge: pick your router.** Quick Setup lists the devices that asked for an address on the router port; pick yours and only it gets the public address, even with a laptop plugged in too. A laptop on that port then gets a 192.168.100.x address with no internet, so the box stays reachable at 192.168.100.1 without the router (handy on one-port boxes like the GN630E). Until you pick one, the first device to ask gets it, now for 2 minutes at a time (was 10), so a laptop that was plugged in first frees it quickly.
- **TR-069, read-only, on by default: your ISP's app can show the fibre again.** The box reports the fibre signal, optics temperature and connected devices to the ISP's management server and refuses anything the ISP tries to change (settings, firmware updates, reboots, factory resets). The TR-069 VLAN and server come from the Quick Setup preset (Unifi: VLAN 209), the stock firmware's settings, the ISP's OLT or DHCP; Advanced > Services > TR-069 shows where each came from, lets you set them, and turns it off. Contributed by marfillaster (#19). Tested on a build host and, with stock settings, on one GN630V; not yet on this model. See docs/TR-069.md in the main AlphaWRT repo.
- **ISP management card on the Fibre page.** Shows whether TR-069 is talking to your ISP, its VLAN and server address and where each came from, and the last 20 changes the ISP tried to make, all refused (only what it tried to change is kept, never the values). Turn it off, or set the VLAN, server address and logins, from the same card.
- **Converge (Philippines) preset in Quick Setup** (shared with the GN630V): automatic IP (DHCP) on VLAN 10. Filling the serial and VLAN from stock firmware only works on the GN630V; here, type the serial from the label. (idiazraz/gn630v-alphawrt#20)
- **Recovers on its own when the Wi-Fi chip hangs.** If the Wi-Fi chip stops answering and can't be reset, the box used to lose its internet connection too, until someone restarted it. It now saves the logs and restarts itself within about a minute (at most once an hour). It does the same if the network service stops answering for 3 minutes.
- **More Wi-Fi names (multi-SSID).** The Wi-Fi page has a new "More Wi-Fi names" card: add up to four extra networks on your home network, each with its own name, password, security and band (both, 2.4 GHz only or 5 GHz only). Handy for smart-home gadgets that only like 2.4 GHz, or a separate password for the kids. Devices on them see your other devices; for visitors, use Guest Wi-Fi.
- **Half-bridge mode** in Quick Setup ("Fibre and your router"): the box does the internet login (PPPoE) and hands the public IP address to your own router (UniFi, MikroTik…) on the LAN port you pick, over DHCP. No double NAT, and you don't lose the box: IPTV, Wi-Fi and its other ports keep working. Your router also gets an IPv6 prefix. When the provider gives a new address, the box restarts that port so your router picks it up.
- **Speed test** page: download, upload, ping and jitter, measured by the box itself against the nearest Speedtest.net servers, or one you pick. Wi-Fi and your own device don’t slow the result.
- **Light and dark mode switch** in the Simple UI (sidebar, or the top bar on a phone) and in Advanced (LuCI): Auto follows your device, or pick Light or Dark. Both share the choice.
- **Change the internet login** (PPPoE username and password) from the Network page, without running Quick Setup again.
- **Fibre page shows the serial number and PLOAM password** the box gives your provider. The password stays hidden until you tap the eye.
- **Tailscale**, with a Tailscale card on the VPN page.
- **Block a device's internet** from the Devices page: tap a device and switch on "Block its Internet". It stays on Wi-Fi and the home network, but can't reach the internet until you unblock it. Not in bridge mode.
- **Network page:** this box's address and DHCP range, where names are looked up (DNS), IPv6, local names and port forwards, all in one place.
- **DNS choice:** encrypted DNS (the default), your provider's DNS, or servers you pick. Pi-hole keeps working with any of them.
- **IPv6 card** on the Network page.
- **Crash log kept across a reboot:** if the box restarts after a crash, the kernel's last messages are still there after the reboot.
- **Kernel modules for zapret and SQM:** NFQUEUE, CAKE and IFB are now included, so both can be installed. SQM only shapes traffic the hardware packet engine doesn't handle; turn offload off if you want it to shape everything ([#4](https://github.com/idiazraz/gn630v-alphawrt/issues/4)).

### Changed
- **New default Wi-Fi.** A fresh install or a reset now broadcasts **AlphaWRT SK-G7220 2.4G** and **AlphaWRT SK-G7220 5G**, password `12345678` (WPA2/WPA3). Set your own name and password in Quick Setup. Wi-Fi country: Malaysia until you pick yours in Quick Setup. Upgrading with your settings kept doesn't change your Wi-Fi.
- **On TIME, the box now tells the fibre network it is TIME's Huawei HG8145X6, not this router's own model.** Choosing TIME in Quick Setup fills in the Huawei model details (equipment ID, hardware and software versions) that a TIME-supplied unit sends. You can still pick another model on the Fibre identity step. TR-069 also stops sending this router's own make and model while it stands in for another brand's box; it stays off there until that model's TR-069 identity is known.
- **2.4 GHz Wi-Fi on Auto now picks channel 1, 6 or 11.** Auto could land on channel 12 or 13, which many devices sold for the US can't see and which overlaps the channel most neighbours use. A channel you picked yourself is kept.
- **Fibre events are kept across a reboot.** The Fibre page event log used to live in memory only, so a reboot or power cut wiped what led up to it. Events are now also saved on the box (a few a day), so after a restart you can still see what happened before.
- **Fibre page no longer blames your fibre for checksum errors it didn't cause.** When frames fail their checksum (CRC) but the fibre itself has no bit errors, the page says your fibre and connector are fine and the frames were damaged before the fibre or could not be decoded by the box.
- **Fibre traffic goes through the hardware packet engine:** wired IPv4 and IPv6 routing over fibre is offloaded, so the CPU stays nearly idle under load. Wi-Fi traffic still goes through the CPU path.
- **Pi-hole catches devices with their own DNS:** with Pi-hole on, devices that set their own plain DNS server are sent to the box anyway, and browsers are told to fall back to it. Devices with strict encrypted DNS (for example Android Private DNS set to dns.google, or an iPhone DNS profile) keep working. Blocking encrypted DNS as well is a switch on the Pi-hole page, "Stop devices skipping Pi-hole", off by default.
- **Every page tidied** on desktop and phone: the VPN page uses the same cards as the rest, Fibre charts are readable on a phone, and notes have an info icon.
- **Home** names the encrypted DNS servers, and the **Wi-Fi page** points printers and older devices to WPA2 only.
- **Network work spread over more CPU cores:** wired and fibre traffic the box handles itself (for example the Speed test, VPN and DNS) was all processed on the first core; LAN now goes to the second core and fibre to the third, so the first core has room left under load.
- **Quick Setup is now one page.** After the first-time setup, Quick Setup shows every setting together with one Save, instead of walking through screen by screen. It no longer asks for a password: first-time setup asks only while the box has none.

### Fixed
- One-port boxes (GN630E): Quick Setup no longer offers "IPTV box on LAN 4", a port the box doesn't have; Quick Setup and the firmware page no longer call every box a GN630V.
- **Bad-checksum (CRC) errors on Huawei OLTs, and the provider's management messages going unanswered.** Some Huawei OLTs (seen on TIME) encrypt their management channel (OMCI) after the first key exchange, and the box never decrypted it. Each message then counted as a damaged frame, got no answer, and the OLT resent it every second, so the Fibre page showed a steady stream of CRC errors on a clean line. The box now decrypts it when the OLT asks for it.
- Half-bridge on a one-port box (GN630E): your router now gets the public IPv6 prefix when the ISP gives only a /64 (TIME), instead of the box keeping it.
- Half-bridge: switching to half-bridge while the fibre is already connected now hands the public address to your router at once, without a reconnect.
- Half-bridge: the box's page at 192.168.100.1 now opens from behind your router, also when the router keeps an address in 192.168.100.x on its WAN.
- Half-bridge: when your provider gives a new IP address, your router now gets it again. Before, it was refused as "in use" and the router stayed offline until the next reconnect.
- Half-bridge on a one-port box (GN630E): the box stays reachable at 192.168.100.1 from behind your router.
- Quick Setup could not save half-bridge or bridge mode on a one-port box (GN630E): "uci.set: Invalid argument".
- Quick Setup no longer turns Pi-hole on by default on boxes with little memory (GN630E); it is still offered.
- **Apps no longer hang after the internet reconnects.** Each time TIME reconnects you (a fibre drop, a reboot), it gives the router a new IPv6 address range. Phones and computers kept their open connections on the old range, which TIME silently drops, so things like YouTube comments or a half-loaded page hung until the app gave up. The router now refuses traffic from the old range straight away, so apps reconnect within a second.
- **After a power cut the clock starts close to the right time.** With no clock battery, the router guessed the time from its newest saved file, and after one power cut it started 17 hours behind until it reached the internet. Every event during an outage got the wrong time. The router now saves a time marker every 30 minutes.
- **Outages no longer wipe the system log.** While the internet was down, the encrypted-DNS helper logged every failed lookup and pushed everything else out of the log within minutes, including the lines that show why it went down. Its log is now off on every model, as it already was on the GN630V, and the scheduled-task lines that filled the log every minute are gone too.
- **Line-error events no longer flood the Fibre log.** A slow trickle of errors added an event every 2 seconds and pushed everything else out. Errors are now reported at most once per 15 minutes, and the burst counted while the box locks onto the fibre after a start or a drop is no longer reported as line damage.
- **Home page no longer shows "Error: USER_REQUEST"** when the internet is down. That code only means the box closed the login itself (for example after the fibre lost its light), not that the login failed.
- **Pi-hole: "Update gravity" ended with a "Permission denied" error.** The lists were updated anyway; the error is gone and the box no longer rewrites its saved Pi-hole settings when nothing changed ([#15](https://github.com/idiazraz/gn630v-alphawrt/issues/15)).
- **iPhones and Macs said the network "isn't compatible with iCloud Private Relay"** while Pi-hole was on. Private Relay now works. While it is on, Safari and the app traffic Apple relays look up names through Apple, so Pi-hole does not filter them. "Stop devices skipping Pi-hole" still turns Private Relay off on your network.
- **The Pi-hole page showed "Something went wrong: Invalid or unexpected token"** and nothing else, in the 0.6.0 test build. It opens again.
- Fibre: on lines with several services (Unifi carries VLANs 500, 400, 600 and 209), a service set up through extended VLAN rules could be sent on another service's channel. Each one now goes only on its own (#7).
- Fibre: VLAN settings from the provider could be applied to the wrong service when two of the fibre link's internal ID numbers happened to match. Each setting now goes only to the part of the link it names.
- **The web pages open over https:// again.** The box makes its own certificate, so the browser warns once that it is self-signed; http:// still works without the warning.
- **LAN 5 keeps working after Quick Setup.** Quick Setup only knew LAN 1-4 and took LAN 5 out of the home network whenever it saved; it now uses every LAN port the box has, and LAN 5 can be picked as a port too.
- **Internet comes up after a reboot on Unifi lines that needed the OLT profile switched by hand.** When the fibre registers but the provider doesn't answer the internet login (PPPoE) within a minute, the box restarts the fibre link once by itself ([#8](https://github.com/idiazraz/gn630v-alphawrt/issues/8)).
- **IPv6 on Unifi (TM) and other PPPoE lines:** turning on IPv6 now asks the provider through a separate DHCPv6 client, which Unifi answers, instead of PPPoE's built-in way, which got no IPv6 on Unifi. Turn IPv6 off and on again on the Network page, or rerun Quick Setup, to switch an existing box over.
- **System log filled with Pi-hole config errors** while the built-in Pi-hole was off and had never been turned on (for example when you use your own Pi-hole server). The status check no longer asks Pi-hole for its settings before it has any.
- **Fibre could stay down for hours after a short line drop:** the provider's equipment kept turning the box away each time it reconnected, until the box restarted. The box now waits a minute before trying again after being turned away twice in a row, and if the fibre has light but no service for 10 minutes, it restarts itself (at most once an hour).
- **The box could restart by itself on fibre**, about once every couple of days: a fault in the fibre driver's line-quality check crashed it. Fixed.
- **2.4 GHz Wi-Fi could stay off after a restart:** on Auto channel, the box could pick channel 14, which Wi-Fi 4/5/6/7 can't use, and 2.4 GHz didn't start. Auto now picks from channels 1-13.
- **Unifi (TM) fibre: no internet, the line registers but never gets service.** The box now tells the provider's equipment about every kind of setting the stock firmware supports, so TM's Nokia equipment no longer stops before setting up the internet connection. Not yet confirmed on a Unifi line.
- **Network page could show only "Something went wrong"** after an upgrade, when a port forward had been made in Advanced (LuCI). The page now opens and lists that forward.
- **Fibre downloads stalled to a crawl** with hardware offload on. Hardware offload is now on by default on fibre too.
- **WireGuard could never be set up:** the VPN page sent you back to the login screen.
- **Guest Wi-Fi had no internet:** with Pi-hole on, guest devices got no DNS server.
- **Renaming many devices stopped the internet** until a reboot: the DNS and DHCP service gave up restarting. It now always comes back.
- **A VLAN the fibre provider tags with a priority now passes traffic.** Some OLTs list a VLAN with a priority attached even when they only check the VLAN number; untagged-priority traffic on it was dropped, so a voice VLAN never got an address ([#7](https://github.com/idiazraz/gn630v-alphawrt/issues/7)).

### Known issues
- Mesh access points need a cable to the main box (no wireless link between boxes yet), and devices don't get help moving between boxes (no fast roaming yet). Never plug boxes in a loop. Guest Wi-Fi isn't available on an access point.
- The TEL (phone) port doesn't work yet: its chip isn't identified.
- Combo and Bridge modes don't get hardware-offloaded bridging yet.


## black-2026-11-02c (2026-11-02)

### Added
- **The same packages as the GN630V:** Pi-hole ad blocking, WireGuard, dynamic DNS, UPnP, Wi-Fi band steering, policy routing and the Prometheus node exporter.

### Known issues
- GPON on a real line and LAN1 at 2.5G weren't tested on this image. GPON registered and passed traffic on a real line with an earlier build.
- A real WireGuard tunnel wasn't tested, and setting one up from the VPN page doesn't work (fixed in Unreleased).

## black-2026-11-02b (2026-11-02)

### Fixed
- **2.5G WAN carried no traffic on a freshly installed box:** the box now sets the board's WAN/fibre switch itself instead of relying on the bootloader setting.

## black-2026-11-02 (2026-11-02)

### Added
- **First public image:** installs from the stock firmware upgrade page, and keeps stock in the other firmware bank.
- **Fibre (GPON) or 2.5G WAN**, chosen at boot. Router in Quick Setup picks the WAN port.
- **Simple UI** with Quick Setup, and LuCI under Advanced.
- **Quick Setup country step** after the password: pick your country so Wi-Fi uses its legal channels and power. Changing it resets each band to an automatic channel and a width the country allows.
- **Fibre provisioning page:** a map of what the ISP's equipment (OLT) set up on the box, with every setting decoded.
- **Advanced menu** grouped into Status, Fibre, Network, Wi-Fi and VPN. One login works for both the Simple UI and Advanced.
- **Hardware offload** for wired routing, and **Wi-Fi 7** through the network processor. 5 GHz runs at 160 MHz.
- LEDs, buttons and USB work.

### Known issues
- On a freshly installed box the 2.5G WAN carries no traffic (fixed in black-2026-11-02b).
- The root password is blank until you set one in Quick Setup.
