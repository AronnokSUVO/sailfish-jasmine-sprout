# Android apps (Waydroid)

Status 2026-12-29, 09:20 Paris: **Android runs** and closes cleanly.
- Confirmed by Shuvo: picture, touch, sound, Chrome, Gmail, Google registration. The app drawer opens with a swipe up from mid-screen.
- Measured: start 18 to 24 s, stop 3 to 4 s, 7.4 MB/s down and 4.6 MB/s up. Chrome opens in 2.2 to 3.8 s. After closing, about 2.6 GB memory is available, as before.
- Asleep 78 % of 10.5 minutes with Android open and the screen off (85 % without Android). Battery drain was too small to measure.
- Not tested: Android's camera, a tap on the top-menu button and on the icon, `setup.sh install` as a whole in its present form.
- Touch needs `persist.waydroid.no_background_subsurface=true`: otherwise lipstick sends touch to neither of the window's two surfaces.
- Android's processor groups had no cores (`AddTidToCgroup failed: No space left on device`): `droid-waydroid-session` makes them first, with cores.

## On, off and the icon
- The top menu's Android button starts and stops the user service `waydroid-session.service`. It follows systemd's signals and never polls.
  `droid-android-topmenu` adds it to the end of the user's own list (dconf `topmenu_shortcuts`; `topmenu_shortcuts_user` marks the list as changed).
- The Waydroid icon starts the same service if needed, then opens the window (`droid-android-open`).
- Closing Android's window doesn't stop Android; the button does. Android doesn't start with the phone.
- `waydroid-runner` is left out: Android hung for 80 s when it was started that way.

## The crash
`BUG_ON(!nslots)` in `lib/swiotlb.c:466`, reached from `__qdf_nbuf_get_tso_info` in the Wi-Fi driver while forwarding a packet.
- Cause, from the source: the driver maps the data behind the packet's headers without checking its length. In forwarded packets that part can be
  empty, with all data in page fragments. If the memory also needs a bounce buffer, a length of 0 stops the kernel.
- Now: `droid-waydroid-network` makes Android split its own packets (`tso`/`gso` off on its card). Switching it off on `wlan0` probably can't work:
  the driver doesn't list it as changeable (confirmed on the phone). Works in the test above.
- Lasting: `patches/kernel-wifi-empty-fragment.patch`. It applies to the kernel source; the driver compiles with it, not run yet. Tethering could hit the same bug.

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
