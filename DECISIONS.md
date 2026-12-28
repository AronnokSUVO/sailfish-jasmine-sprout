# Decisions

## 1. Android 11 base (`hybris-18.1`), 2026-12-28
- Alternatives: Android 10 (`hybris-17.1`), Android 15 (`hybris-22.2`).
- Why: a port for the same chip (Asus X01BD) reports Sailfish 5.1.0.11 working on this base with a 4.4 kernel.
  The 2021 Mi A2 work on Android 10 64-bit says "Not booting yet!" in its build notes, and its last release (2021-07-26) is
  labelled non-booting (Reported). The last one not labelled that way is Sailfish 4.0.1.48 from 2021-03-23. A Mi 6X port on Android 15 has not booted either.
- Cost: needs LineageOS 18.1 installed under Sailfish, instead of stock Android's drivers.
- Revisit if: LineageOS 18.1 does not start on this phone.

## 2. Linux 4.4 kernel from `lineage-18.1`, 2026-12-28
- Why: it matches the Android 11 drivers and the reference port. Moving to 4.19 would change two things at once.
- Risk: 4.4 no longer gets upstream fixes, and future Sailfish or Waydroid versions may need newer features.

## 3. Virtual terminals stay on (`CONFIG_VT=y`), 2026-12-28
- Why: the Sailfish kernel checker requires it, and the 2021 Mi A2 port used it.
  The Asus port turned it off and then needed several service workarounds.

## 4. Closed-source driver files are not stored here, 2026-12-28
- The build uses empty vendor makefiles. The phone gets the real files from its LineageOS installation.
- Assumed to be enough for the build. The first hosted build tests this.

## 5. Sailfish 5.2.0.23 first, 2026-12-28
- Shuvo asked to start with the newest version. It was released to all devices on 2026-10-26 (Reported, for 5.2.0.22).
- Jolla publishes build tools for 5.2.0.23, not 5.2.0.22, and phone packages for both. The port uses 5.2.0.23 throughout.
- Risk: the reference port reports 5.1.0.11 working, not 5.2. If 5.2 fails to start, 5.1.0.11 is the comparison build.

## 6. Full builds run on GitHub Actions, 2026-12-28
- Shuvo created the public repository for this.
- Why not the Mac: Android 11's build tools are for x86-64 Linux, and Sailfish's Platform SDK is 32-bit x86.
  Apple's Rosetta does not run 32-bit x86, so that part would need slow emulation.
  The Mac's disk also showed 31 GB free on 2026-12-28, not 100 GB.
- Why not the Claude cloud machine: it cannot reach the Sailfish and Android source servers, and has 60 GB free.
- The Mac is still used for backup, installing and testing.
