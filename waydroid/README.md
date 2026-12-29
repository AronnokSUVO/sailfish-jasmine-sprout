# Android apps (Waydroid)

Status 2026-12-29, 07:45 Paris: **Android runs.** Start 24 s, then over 7 minutes without a crash, with 20 MB down (7.4 MB/s) and 20 MB up (4.6 MB/s).
2065 MB memory available with Android open, 2697 MB before. SurfaceFlinger names the Adreno 512.
Not tested: sound, Google sign-in, battery, clean-up after a full session. Before the fix below, the phone crashed 7 s after the start.
Touch works since 08:25 (Shuvo): `persist.waydroid.no_background_subsurface=true`. Without it, lipstick sends touch to neither of the window's two surfaces.
On the phone it was set by hand; the installer now sets it through `waydroid.cfg` (that way, and the processor groups below, not tried yet).
Android's processor groups had no cores (`AddTidToCgroup failed: No space left on device`): `droid-waydroid-session` now makes them first, with cores.
Only 11 new packages, no Sailfish package changed. `droid-waydroid-vibrator.service` works; the Adreno driver loads.

## The crash
`BUG_ON(!nslots)` in `lib/swiotlb.c:466`, reached from `__qdf_nbuf_get_tso_info` in the Wi-Fi driver while forwarding a packet.
- Cause, from the source: the driver maps the data behind the packet's headers without checking its length. In forwarded packets that part can be
  empty, with all data in page fragments. If the memory also needs a bounce buffer, a length of 0 stops the kernel.
- Now: `droid-waydroid-network` makes Android split its own packets (`tso`/`gso` off on its card). Switching it off on `wlan0` probably can't work:
  the driver doesn't list it as changeable (confirmed on the phone). Works in the test above.
- Lasting: `patches/kernel-wifi-empty-fragment.patch`. It applies to the kernel source; not compiled or tried. Tethering could hit the same bug.

## Choice
- Jolla's own Android App Support is not offered for community ports.
- Waydroid runs Android in a container on the phone's own kernel. No second system starts, no partition is written.
- Android 11 files (LineageOS 18.1 with the `HALIUM_11` vendor part), because the phone's drivers are Android 11 (`ro.vndk.version` 30).
  Android 13 files are newer, but this 4.4 kernel has no `BPF_SYSCALL`. Android 11 has a path for kernels older than 4.9; the phone's own LineageOS 18.1 uses it.
- Cost: the Android 11 system file is from 2025-06-28 with security patches up to 2024-02-05, and no newer one was found.

- The version with Google Play (GAPPS), because Shuvo uses Chrome, Gmail, Photos and Drive (2026-12-29). Google blocks sign-in on
  uncertified devices until the owner registers the device number at https://www.google.com/android/uncertified with their own account.

## Read on the phone, 2026-12-29
- The three `puddlejumper` binder devices, namespaces, overlay files, `veth`, bridge, NAT and `CHECKSUM` are there: no kernel change planned.
- 41 GB free, 3.7 GB memory with 2.5 GB available.
- Missing: `lxc`, `dnsmasq`, the Python binder module and Waydroid itself. They come from the community repository (chum), which is switched off again after the installation.

## Known traps
- Waydroid shares `/sys/kernel/debug` with Android. Reading `adsprpc` files there crashes this kernel (KNOWN_ISSUES 28), so `droid-waydroid-fixup` leaves it out before every start.
- Waydroid unmounts `/sys/fs/cgroup/schedtune` (seen), leaves network forwarding on (seen), and opens `/dev/ion`, `/dev/fb0` and `/dev/video*`
  to all programs (seen). `droid-waydroid-session` puts all three back when Android stops.
- Don't set `Qt.BypassWindowManagerHint` on its window: that turns off the home gesture at the left edge.

## Use
`devel-su sh setup.sh check`, then `install`; `remove` takes out what was added and keeps the Android apps' data.

## To test
Chrome, Gmail, Photos, Drive and a file manager. Then: start, touch, picture, sound, internet, camera, keyboard, sleep and wake, going home, native apps afterwards; memory and battery with Android open, in the background and closed.
