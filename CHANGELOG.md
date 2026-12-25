# Changelog

Every AlphaWRT release for the Skyworth SK-G7220 Black, newest first, in plain words. The full notes for each release (downloads, what was tested) are on the [releases page](https://github.com/idiazraz/alphawrt-sk-g7220/releases).

The web UI, Pi-hole, Wi-Fi and VPN packages are shared by every AlphaWRT model and come from the [GN630V](https://github.com/idiazraz/gn630v-alphawrt) project. The shared changes the Black carries are listed here too.

How this file is kept:
- Every change a user or tester would notice gets a line under **Unreleased**, in the same commit as the change.
- The groups are **Added**, **Changed**, **Fixed** and **Known issues**. Lines say what the user sees, not how the code does it. A line ends with the GitHub issue it closes, if any.
- At a release, **Unreleased** becomes `## <version> (<date>)`, and the release notes' "What's new" section is copied from it.

## Unreleased

## 0.7.2 (2026-12-26)

### Fixed
- **The web page stopped working after about 16 hours.** It refused the right password, and pages stayed empty until the box restarted. Internet and Wi-Fi kept running. This was new in 0.7.1.

## 0.7.1 (2026-12-24)

### Added
- **Know when a new version is out.** Home and System show a notice with a link when a newer AlphaWRT has been released for this model. Your browser asks GitHub for it, once a day at most; the box itself doesn't.
- **Home warns about missing passwords:** when the box has no admin password, or your Wi-Fi still uses the first one (12345678).
- **Port forwards and VPN tell you when they can't work.** If your provider gave the box an address nobody outside can reach (CGNAT), or another router is in front of it, the Network and VPN pages say so and what to do about it.
- **Port forwards: pick the device from a list.** The same step can keep its address fixed, so the forward doesn't stop working later. Local names offer the list too.
- **TR-069, read-only, on by default: your ISP's app can show the fibre again.** The box reports the fibre signal, optics temperature and connected devices to the ISP's management server and refuses anything the ISP tries to change (settings, firmware updates, reboots, factory resets). The TR-069 VLAN and server come from the Quick Setup preset (Unifi: VLAN 209), the ISP's OLT or DHCP; Advanced > Services > TR-069 shows where each came from, lets you set them, and turns it off. It stays off on TIME while the box stands in for TIME's Huawei. Contributed by marfillaster ([#19](https://github.com/idiazraz/gn630v-alphawrt/issues/19)). Tested on one GN630V; not yet on this model. See [TR-069.md](https://github.com/idiazraz/gn630v-alphawrt/blob/main/docs/TR-069.md).
- **ISP management card on the Fibre page.** Shows whether TR-069 is talking to your ISP, its VLAN and server address and where each came from, and the last 20 changes the ISP tried to make, all refused (only what it tried to change is kept, never the values). Turn it off, or set the VLAN, server address and logins, from the same card.

### Changed
- **Newest OpenWrt underneath** (22 December 2026) with Linux 6.18.68: about a thousand upstream changes since 0.7.0, with newer Wi-Fi drivers.
- **Access points on a cable join after about half a minute,** no longer at once: the main box first makes sure they really are on a cable.
- **A new access point needs this version too.** The main box doesn't let one with an older AlphaWRT join any more, and its Mesh page says so: update the access point first. Access points that already joined keep working.
- The background monitor of the fibre line needs about half the processor time it did.
- Quick Setup no longer offers "Router only" on a box with one port and no Wi-Fi: it would have left no way in.
- On a mesh access point, the pages no longer offer what only the main box can do: blocking a device's internet, giving it a fixed address, moving the network's address, and the Wi-Fi name and password.

### Fixed
- **Security, please update if you run 0.7.0:** any device on your home network could take full control of the box through the mesh function, even if you never set up a mesh. The first release (`black-2026-11-02c`) doesn't have this problem.
- **Security fixes from OpenWrt** since 0.7.0, for DNS and DHCP (dnsmasq, odhcpd), SSH (dropbear), Wi-Fi (hostapd), Wi-Fi steering in a mesh (usteer), dynamic DNS and the Linux kernel. The worst one: a forged DNS answer could run commands on a box that uses dynamic DNS.
- **Security:** messages from your provider are always shown as plain text in Advanced. Before, they could run as a script in the admin pages.
- **Security:** an access point only installs firmware offered by its own main box. It gets a key for this when it joins. If it says that key is missing (main box reset, or updated long after the access point), hold the WPS button on both once.
- **Security:** a Wi-Fi device can't pass itself off as a cabled access point and join the mesh by itself any more.
- **Settings no longer wiped at every start** when the first block of the settings flash is worn or a power cut hit it. A power cut during the very first start could also leave the box unable to keep any settings.
- **Fibre that registers but gets no answer to the internet login** is restarted by the box again. This stopped working in 0.7.0.
- **Fibre:** when the box restarts a stuck fibre line and that fails, it keeps trying every 10 seconds. Before, the fibre could stay off until you restarted the box. A box also no longer tries the line for a moment with a made-up serial number while it loads your settings.
- **The Fibre page's events are complete again** (registered, signal lost, what the provider's equipment said) and survive a power cut. Most were missing in 0.7.0.
- When the box loses power it tells your provider so, instead of reporting an equipment fault.
- **No more restart every hour on a line that isn't registered.** The fibre watchdog now only steps in when the fibre worked since the last start, and never when the provider has blocked the box.
- **Saved settings are no longer undone** when the box answered slowly, and the page no longer says "undone" when they were kept. If the box stops answering altogether, it says that it can't tell.
- **A change the box has undone stays undone.** It used to come back with the next thing you saved.
- **Two people changing settings at the same moment:** the second one's page could say "saved" when the box had skipped the change, and the first one's change lost its safety net. Now the page says the box is busy and to try again in a minute or two.
- **Quick Setup's "Finish" works however long you take.** After 5 minutes your login had ended and the button did nothing. A login now lasts an hour, as in Advanced, and if you do have to log in again, first-time setup goes on where you were. It also tells you now when ad blocking couldn't be set up.
- **A restart that doesn't start no longer looks as if it worked.** The page showed "Restarting", reloaded, and nothing had happened, because your login had ended. Now it asks you to log in.
- **A backup that went in only partly says so,** and asks you to restore it again before you restart the box.
- **Pages open in two tabs:** after the box restarts and you log in again in one, the other goes on with that login. It used to throw the new login away.
- **The red fibre light works.** It blinks when no light comes in over the fibre, as with the stock firmware. It stayed off before.
- **One mistyped address can't take the network down any more.** A wrong DNS server, a wrong fixed address, or one address kept for two devices stopped DNS and new connections for every device. The pages refuse them now.
- **"The box isn't answering"** shows when the box restarts or you left its network. Before, pages blamed your provider or your password. They carry on by themselves when it's back.
- **Quick Setup no longer changes settings you didn't touch:** Wi-Fi security ("WPA2 only" for an older printer, say), a band you switched off, IPv6 off, the LAN ports, and which VLANs go to your router stay as they are.
- Bridge mode: saving Quick Setup again applies the "only tagged VLANs" filter to a box that was already in bridge mode, and clearing your router's address removes it.
- **Half-bridge: your router gets IPv6 for its own network.** It only got an address for itself before, so devices behind it had no IPv6. On lines with a small prefix (/60 or /64) the router gets it and this box's own LAN and Wi-Fi use IPv4. A /64 can't be passed on to the network behind the router.
- **Half-bridge: your router notices when the internet is down,** so its failover works. After 30 seconds without the internet login its port restarts once, and once more when the line is back.
- **Half-bridge: the box stays reachable at 192.168.100.1 while the internet is down.** On a box with one LAN port, a wrong PPPoE password locked you out before.
- **Half-bridge: the router is told the line's real packet size (MTU)** instead of always 1492.
- **Half-bridge: Home shows whether your router has the public address.** It always showed the router as down.
- Half-bridge: leaving the mode brings the internet back without a restart, and a phone on the USB port works as backup for the box's own network and Wi-Fi (not for your router).
- **Your home network no longer lands on the guest network's addresses** when it moves off your internet router's. The guest network moves too when the internet side uses its addresses.
- Mobile internet on "Always": nothing leaves by the main connection any more. IPv6, which the phone doesn't give, is off meanwhile and comes back when you switch to another setting.
- Pi-hole: a block list picked while the lists were still loading is kept, the page updates by itself after a save, and Advanced > Pi-hole saves without a new password.
- Network page: an address on the guest network or the VPN is refused, and local names follow when the home network moves.
- Devices page: renaming a device keeps its other addresses in a fixed-address entry.
- VPN page: "Copy public key" works.
- Fibre provisioning map: a few values at the end of an entry showed the wrong number.
- Home: CPU use is right after 124 days without a restart.
- Fibre in Advanced: the equalisation delay (EqD) shows again, and checksum errors your fibre didn't cause are no longer blamed on it.
- **2.4 GHz Wi-Fi on Auto really stays on channels 1, 6 and 11.** The 0.7.0 notes said so, but new boxes still used all 13.
- **Encrypted DNS is really on by default now,** as earlier notes said. DNS servers you typed in are kept. If you prefer your provider's DNS, pick it on the Network page; it stays that way.
- **A box that was unplugged for months gets back online.** Its clock was too far behind for encrypted DNS, so it couldn't find a time server to correct it.
- When the internet is down on a line without a login (automatic IP), the advice no longer sends you to check a username and password.
- Speed test: without internet, or behind a provider's sign-in page, it says so right away instead of hanging.
- A page left open during an update loads the new version by itself, instead of getting stuck on an error.
- Lists you opened stay open, and the fibre log no longer jumps back to the top every few seconds.
- Messages about a problem stay on screen twice as long, and a new message replaces the old one instead of covering it.
- Mesh: an access point you removed with "Forget" stays removed.
- Hotspot sharing block: turning it on also stops connections that are already open, it covers a guest network made later, and "Clear list" works on a mesh access point too.
- VPN: a new device gets the first free address, so adding devices keeps working after many were added and removed.
- Logging in over SSH shows the AlphaWRT version instead of "OpenWrt SNAPSHOT", and the right address for the web pages. It said `http://192.168.1.1/24`, and kept the old address after you changed it.
- The System page shows the AlphaWRT version too, and no longer offers a firmware update this model can't do yet; it links to the guide instead.
- The project link in the footer and on the login page now opens the SK-G7220's own GitHub page, not the GN630V's.
- **Wi-Fi chip hanging after a day or two (not proven yet).** Newer upstream Wi-Fi driver fixes are in: the driver waits longer before it decides the chip has stopped answering, which is what used to start the endless reset loop, and it handles commands lost during a reset better. If the chip does need a full reset, the box now also stops and restarts the network processor that shares the Wi-Fi chip's buffers, which the driver used to skip. No box has run this long enough to say it's cured. If the chip still hangs, the box saves the logs and restarts itself, as in 0.7.0. ([#6](https://github.com/idiazraz/alphawrt-sk-g7220/issues/6))

### Known issues
- The automatic fibre restart, the power-loss message, the clock fix and the red fibre light haven't been tried on a real box yet.
- **The fibre changes haven't been tried on a live line yet:** registering at the start, restarting a stuck line, and half-bridge.
- The new full reset of the Wi-Fi chip hasn't been tried on a real SK-G7220 yet. If the driver reports that it failed, the box restarts itself (at most once an hour). If Wi-Fi stays down and the box doesn't restart, save `dmesg` and `logread`, then power-cycle it.

## 0.7.0 (2026-12-20)

### Added
- **Access points update with the main box.** When you install new firmware on the main box (System page), its mesh access points of the same model get the same file from it, check it and install it first, keeping their settings. The Mesh page shows which AlphaWRT version each access point runs. Access points still on a test build before 0.7.0 are updated on their own System page once.
- **Mesh link speed test.** "Test speed" on each access point on the Mesh page measures the real speed between the boxes, both ways, over cable or the wireless link (about 30 seconds).
- **Guest Wi-Fi on mesh access points.** Your guest network now reaches every access point, over cable or the wireless link. Guests still get their address and internet from the main box and can't reach your home network.
- **Mesh access points carry your extra Wi-Fi names too** (Wi-Fi page, "More Wi-Fi names"), not just the main one, so devices on them keep Wi-Fi all over the house.
- **Fast roaming (802.11r) in a mesh.** Once an access point has joined, phones move between the boxes without a full reconnect (calls and video don't drop). It's on by default; turn it off on the Mesh page if an old device can't join the Wi-Fi. A single box without access points doesn't use it.
- **Backup internet from your phone.** Plug a phone (iPhone or Android, with USB tethering on) or a USB modem into the USB port: while the fibre is down the box uses its mobile data, and goes back to the fibre by itself when it returns. Home says "Internet through your phone", and the new Mobile page shows the phone and lets you choose backup, always or off. Not tested on an SK-G7220 yet.
- **Internet traffic on Home.** A graph of your internet speed, down and up, for the last 24 hours or live. It counts traffic the hardware forwards too. The history is kept in memory, so it starts again after a restart.
- **Speed per device.** The Devices page shows how fast each device is downloading and uploading right now, busiest first. Cabled devices are counted per LAN port, so a port with a switch on it shows the total.
- **Pair a mesh access point with the WPS button.** Hold WPS for 5 seconds on the main box (or press "Add access point" on its Mesh page), then on the new box. The WPS lights blink for 2 minutes and stay on for 10 seconds once the box has joined. Every box that asks in those 2 minutes joins without approving it by hand, and a fresh box turns itself into an access point. A box that joins with no admin password of its own takes the main box's. A short press of WPS does nothing.
- **Access points without a cable.** An access point with no cable links to the mesh over a hidden 5 GHz connection, to the main box or to the access point with the strongest signal, and the Mesh page shows which link each box uses. A cable always wins: plug one in and the wireless link stops; pull it out and the box is back on wireless within about 30 seconds.
- **Cabled access points join by themselves.** A box plugged in by cable is approved without a click. The Mesh page switch "Approve cabled access points by themselves" (on by default) turns that off. A box approved this way never receives the main box's admin password; only one paired with the WPS button, "Add access point" or approved by hand does.
- **Help moving between boxes.** Phones and laptops are told about the other boxes' Wi-Fi (802.11k) and asked to move when another box is a better fit (802.11v).
- **Loop guard on access points.** Access points run STP, so a cable loop between boxes no longer floods the network. A newly plugged port on an access point takes about 8 seconds before it passes traffic.
- **Mesh: more AlphaWRT boxes, one Wi-Fi.** Quick Setup has a new "Mesh access point" mode. Plug the box into your main AlphaWRT box with a cable (on any port, or into another access point, so boxes can be chained), approve it once on the main box's new Mesh page, and it takes the main box's Wi-Fi names, passwords and hotspot block, and keeps them in step within 10 seconds of a change. The main box stays the only router and DHCP server. Access points get their address from the main box, and a computer plugged straight into one can always open it at 192.168.254.1.
- **Mesh page with a live map.** The main box shows your network as a tree: internet, main box, then each access point under the box it's plugged into, with its port, cable speed, online/offline, its Wi-Fi devices and live download and upload for the internet, every box and every device. Boxes asking to join wait there for your approval.
- **Hotspot block on access points too.** In mesh access point mode the hotspot block works on the bridge, so devices on the access point's Wi-Fi and ports can't share their connection on either.
- **Block hotspot sharing.** A new switch on the Network page stops devices on your Wi-Fi or cables from sharing their connection on, with a phone hotspot or a router of their own. Their own internet keeps working. It works by the hop count (TTL) of the shared traffic, lists which devices tried in the last day, and is off by default. It also blocks a mesh node or router in router mode behind the box; access points and switches are fine. A phone set up to hide its hotspot (changed TTL) can still get through.
- **Recovers on its own when the Wi-Fi chip hangs.** If the Wi-Fi chip stops answering and can't be reset, the box used to lose its internet connection too, until someone restarted it. It now saves the logs and restarts itself within about a minute (at most once an hour). It does the same if the network service stops answering for 3 minutes.
- **Flood protection for port forwards.** A flood of fake connection attempts (a SYN flood) on a port you forward could fill up the device behind it, and the box's own flood guard only covered the box itself. Now, when a flood hits a forwarded port, the box answers the connection attempts itself and only lets real clients through to your device. It turns on by itself within a second and turns off 10 minutes after the flood stops; normal traffic keeps the usual fast path. Its state and counts are on the Network page, under Port forwards, where you can also set it to always on or off. It covers IPv4 TCP forwards; forwards the firewall limits (by source, schedule, or a block rule) stay with the firewall as before. See [docs/FLOOD-PROTECTION.md](docs/FLOOD-PROTECTION.md).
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
- **Phones move to the nearer box in a mesh.** A phone that stays on a far box (weaker than -70 dBm) while another box hears it at least 8 dB better is now asked to move there, and with fast roaming the move takes under a second. A phone that says no stays where it is. If no box is better, the box asks again only every 5 minutes, so phones at the edge of a single box don't keep scanning.
- Mesh: access points set their clock from the main box, and the main box serves the time to the LAN (not the guest network or the internet side).
- Mesh: access points take the main box's time zone, so their clocks and logs match it.
- A new guest network is named "AlphaWRT <model>-Guest", without "2.4G".
- On the Wi-Fi page, turning on "Same name and password on both bands" offers "AlphaWRT <model>" instead of the 2.4 GHz name.
- The menu on the left shows its icons again.
- **One Wi-Fi name by default:** with "Same name and password on both bands" on, Quick Setup now offers "AlphaWRT <model>" instead of the 2.4 GHz name with "2.4G" on the end.
- 160 MHz is offered on the Wi-Fi page only where the radio supports it.
- Quick Setup sets the box's time zone from the device you set it up on, in any country, with daylight saving where it applies. Before, only Malaysia got a time zone and every other box stayed on UTC.
- The Fibre page is hidden in Router and Mesh access point modes, where the fibre isn't used.
- 5 GHz Wi-Fi now uses 80 MHz on channels 36-48 by default (was 160 MHz). At 160 MHz the box had to check for radar for a minute every time its Wi-Fi restarted or a mesh access point linked up, and 5 GHz was off meanwhile. Upgrading switches a 160 MHz setting to 80 MHz once; you can pick 160 MHz again on the Wi-Fi page.
- **A new look for the web interface.** Same colours as before, a shorter menu grouped into Connection, Extras and This box, and the box's model, mode and online state at the top of the menu.
- **Home shows the connection at a glance**, like the stock status page: each service on the fibre (Internet, Voice, ACS, IPTV) with its VLAN and address, then the fibre reading (Rx, Tx, optics temperature, line state). Box details moved to the System page.
- **Shorter pages.** Settings few people change are folded under "More settings": IPv6, local names and hotspot sharing on Network; extra Wi-Fi names, band steering, and each band's channel and width on Wi-Fi; line errors, events and ISP management on Fibre. Help text is shorter throughout.
- **2.4 GHz Wi-Fi on Auto now picks channel 1, 6 or 11.** Auto could land on channel 12 or 13, which many devices sold for the US can't see and which overlaps the channel most neighbours use. A channel you picked yourself is kept.
- **Fibre events are kept across a reboot.** The Fibre page event log used to live in memory only, so a reboot or power cut wiped what led up to it. Events are now also saved on the box (a few a day), so after a restart you can still see what happened before.
- **Fibre page tells ISP-side damage from fibre damage.** When frames arrive with bad checksums (CRC) but the fibre itself has no bit errors, the page now says the damage happened before the fibre, at the ISP, instead of blaming your line or connector.
- **Fibre registration follows the GPON timing rules more closely** (from the upstream airoha kernel): the box repeats its acknowledgements to the provider's OLT three times as the standard asks, answers the OLT's password request one step earlier, and no longer pauses to print log lines while it registers. Test build: this targets the fibre dropping right after it connects on the new base.
- **Once you have a TCP port forward, a connection through the box that stays silent for over 24 hours ends.** Flood protection needs this whenever it's set to Automatic (the default) or Always on, not only during a flood. It affects connections with no keepalives, such as an idle SSH session; they reconnect. Set flood protection to Off to go back to the old behaviour.
- **New base: the latest upstream airoha OpenWrt and kernel**, the same as the GN630V. The Black now builds on Sirherobrine23's current airoha OpenWrt branch and its airoha_all kernel (6.18.64), with the open fibre (GPON) stack maintained upstream. Fibre registration and OMCI come from upstream; AlphaWRT keeps its own fixes on top, and the choice between fibre and the 2.5G WAN port works as before.
- **Fibre traffic goes through the hardware packet engine:** wired IPv4 and IPv6 routing over fibre is offloaded, so the CPU stays nearly idle under load. Wi-Fi traffic still goes through the CPU path.
- **Pi-hole catches devices with their own DNS:** with Pi-hole on, devices that set their own plain DNS server are sent to the box anyway, and browsers are told to fall back to it. Devices with strict encrypted DNS (for example Android Private DNS set to dns.google, or an iPhone DNS profile) keep working. Blocking encrypted DNS as well is a switch on the Pi-hole page, "Stop devices skipping Pi-hole", off by default.
- **Every page tidied** on desktop and phone: the VPN page uses the same cards as the rest, Fibre charts are readable on a phone, and notes have an info icon.
- **Home** names the encrypted DNS servers, and the **Wi-Fi page** points printers and older devices to WPA2 only.
- **Network work spread over more CPU cores:** wired and fibre traffic the box handles itself (for example the Speed test, VPN and DNS) was all processed on the first core; LAN now goes to the second core and fibre to the third, so the first core has room left under load.
- **Quick Setup is now one page.** After the first-time setup, Quick Setup shows every setting together with one Save, instead of walking through screen by screen. It no longer asks for a password: first-time setup asks only while the box has none.

### Fixed
- Devices page: phones and laptops on a mesh access point's Wi-Fi now show as Wi-Fi on that access point (for example "Wi-Fi 5 GHz on AlphaWRT-GN630V-4D36"), with their signal and speed, instead of "Cable or other".
- Mesh and Network pages: device names no longer end in ".lan".
- Mesh: phones asking where they can roam now get the other boxes' Wi-Fi in the answer (802.11k). Band steering used to wipe that list every second.
- The Fibre page's event log no longer fills with "light is weak: -40 dBm" when no fibre is plugged in, and stops writing those lines to flash every few minutes.
- Mesh: after an access point's cable was plugged back in while it was on its wireless link, devices cabled to the main box sometimes couldn't reach that access point (or the devices behind it) until they were unplugged or the box restarted. The main box's switch kept sending their traffic to the wrong place; it now follows them to the cable.
- Mesh: after a Wi-Fi restart the main box could move its 5 GHz Wi-Fi from channel 36 to 40 while its access points stayed on 36, and a wireless access point couldn't link until both matched. 5 GHz now stays on the channel you set.
- A mesh access point's Home page no longer shows an empty "Internet traffic" card; the main box's Mesh page shows each access point's traffic.
- **Mesh access points blinked the red fibre alarm light**, though they don't use the fibre. It stays off now, as in Router mode.
- **On a mesh access point, Wi-Fi name and password changes were undone within seconds** (they come from the main box). The Wi-Fi page now shows them read-only and says to change them on the main box; channel and width can still be set there.
- **Saving a page with nothing changed** no longer shows an error.
- **Mesh: no more network flood when an access point's cable comes back.** If an access point was on its wireless link and its cable was plugged back in (or it started up with the cable in), both links could carry traffic at once and flood the network for up to a minute. Now a cable plugged into an access point that's on its wireless link is checked for a few seconds first: if it leads to the main box, the wireless link drops; if it's a computer or TV of its own, nothing changes.
- Mesh page: an access point on the wireless link showed no traffic; its speed now comes from the Wi-Fi link's own counters.
- Mesh: an access point that switched to its wireless link could show up twice on the main box's Mesh page, once as offline. It now keeps one identity, and an entry left from before merges by itself.
- Mesh: when the main box restarts, its cabled access points no longer switch to the wireless link and back (each switch dropped their Wi-Fi devices for a moment). A pulled cable still moves to wireless within about 30 seconds, and each switch now restarts the access point's Wi-Fi once instead of up to three times.
- Two boxes cabled together had no link at 1 Gbps (or none at all): both ports insisted on being the master end. Ports now prefer master instead, so box-to-box cables link at 1 Gbps.
- Mesh page: the internet and access point speeds now count traffic the hardware forwards; at full speed they showed almost nothing.
- A mesh access point now shows on the main box under the name Quick Setup gave it (AlphaWRT-<model>-<code>), not "AlphaWRT".
- After a box switches to access point, its LAN ports restart for 3 seconds, so a computer plugged into it gets a new address from the main box instead of losing the connection.
- **Wi-Fi client mode works.** A Wi-Fi interface set to client (station) mode, used to get the internet from another Wi-Fi network, never came up: the log said "Could not set the interface flags" and the interface was removed again. It now connects and gets an address (from the GN630V, [gn630v-alphawrt#24](https://github.com/idiazraz/gn630v-alphawrt/issues/24)).
- **Hardware offload works on fibre again.** On the new kernel the SK-G7220 sent all internet traffic through the CPU: the chip's forwarding engine refused every fibre connection. It now handles them, as it did on the older firmware, which leaves the CPU free when several devices are busy at once. If downloads ever stall after this update, turn off hardware offload on the Network page and report it.
- **Apps no longer hang after the internet reconnects.** Each time TIME reconnects you (a fibre drop, a reboot), it gives the router a new IPv6 address range. Phones and computers kept their open connections on the old range, which TIME silently drops, so things like YouTube comments or a half-loaded page hung until the app gave up. The router now refuses traffic from the old range straight away, so apps reconnect within a second.
- **After a power cut the clock starts close to the right time.** With no clock battery, the router guessed the time from its newest saved file, and after one power cut it started 17 hours behind until it reached the internet. Every event during an outage got the wrong time. The router now saves a time marker every 30 minutes.
- **The kernel log no longer shows the serial numbers of other customers' fibre boxes.** When the ISP's exchange assigned IDs to boxes sharing your fibre, their full serials went into the log. Logs get pasted into bug reports, and on some ISPs a serial is all it takes to use someone else's line. Only the maker code is logged now.
- **The fibre safety net works again on the SK-G7220 test images.** Its fibre check read the state from a tool those images don't have, so it never fired. It now restarts the fibre link after 5 minutes with light but no registration, and reboots after 10 as before.
- **Outages no longer wipe the system log.** While the internet was down, the encrypted-DNS helper logged every failed lookup and pushed everything else out of the log within minutes, including the lines that show why it went down. Its log is now off on every model, as it already was on the GN630V, and the scheduled-task lines that filled the log every minute are gone too.
- **The fibre comes back by itself after a drop.** After a fibre cut or ISP maintenance the box could stay offline with the light back until you rebooted it. It now picks the light up again on its own, and if it still has light but no registration after 2 minutes it restarts the fibre link the way a reboot would, then tries again less often. (GPON models on the new base: GN630V, SK-G7220.)
- **Line-error events no longer flood the Fibre log.** A slow trickle of errors added an event every 2 seconds and pushed everything else out. Errors are now reported at most once per 15 minutes, and the burst counted while the box locks onto the fibre after a start or a drop is no longer reported as line damage.
- **Home page no longer shows "Error: USER_REQUEST"** when the internet is down. That code only means the box closed the login itself (for example after the fibre lost its light), not that the login failed.
- **SSH and the web page sometimes broke on the new base (SK-G7220).** Now and then the router put 16 stray bytes at the start of its replies on the LAN ports, so SSH refused to connect and pages failed to load until it cleared. The send path that caused it is off on this chip; the system splits large sends itself instead. Test build.
- **Fibre on the new base: the box tells the OLT its real identity.** When the OLT asked over OMCI, the box answered with placeholder values (vendor AIRH, model XPON-ONU, a random serial) instead of the ones in its fibre settings, because those were only applied after the answers were built. A Huawei OLT saw two different serials, failed the login and dropped the fibre a moment after it connected, over and over. Test build.
- **Home, Fibre and Quick Setup said "No light from the fibre" on the new base even with a good signal.** The pages still asked the old fibre service for the light level and line state. They now read the fibre status from the new one, and so does the LuCI status page (shared AlphaWRT pages).
- **LAN1 and the Ethernet WAN port work on the new base.** A newer driver for the four 1G LAN ports kept the 2.5G chip behind LAN1 and the Ethernet WAN port from starting. The 1G ports use the same plain driver as before again.
- **Fibre on the new base: the box no longer claims China Telecom style login (LOID) support it doesn't have.** When the provider's equipment asks, it now answers like the older firmware did, as a box without that feature, instead of claiming the feature with no LOID set. If your provider does give you a LOID, enter it in the xPON settings.
- **LAN1 and the Ethernet WAN port come back when their 2.5G chip fails to start.** On the newer base, the chip behind LAN1 or the Ethernet WAN port sometimes did not start at boot, or after the port was unplugged and replugged, and the port stayed dead until a reboot. The box now resets the chip and loads it again (up to three tries).
- **Fibre on the new base: the box never sent its serial number and password.** The fibre agent crashed as it started (a lookup table went missing upstream), so the provider's equipment never let the line in. Fixed.
- **Hardware offload (NPU) on the new base.** Its firmware was missing from the image, so the NPU never started and all traffic went through the CPU. The stock NPU firmware (1456.62, the same as the current release) is back in.
- **Router mode: the line monitor no longer polls the unused fibre side every 2 seconds**, which kept the CPU busy with nothing plugged into the fibre port ([#11](https://github.com/idiazraz/gn630v-alphawrt/issues/11)).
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
- Mesh: pairing over the air needs the new box within reach of the main box (afterwards it can link through an access point).
- This 0.7.0 image has not been booted on an SK-G7220 yet. Test builds of the new base ran on one on a live fibre line; back up the stock firmware first (`tools/stock-backup.sh`) and have a UART cable at hand (docs/HARDWARE.md).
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
