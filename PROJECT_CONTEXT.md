# Project context

Goal: a genuine Sailfish OS for daily use on one Xiaomi Mi A2, finished to the standard of a phone that shipped with it.
It should match stock Android for stability, speed, battery life and polish (Shuvo's project instructions, 2026-12-28).
Priorities, in order: boot, hardware, native apps, stability, battery, modern apps, design.

- Device: Xiaomi Mi A2, `jasmine_sprout`. Not the Mi A2 Lite, not the Mi 6X (`wayne`).
- Bootloader unlocked, phone may be wiped (Shuvo, 2026-12-28).
- Computer: MacBook Air M5, 16 GB RAM. No Linux computer.
- Claude writes the code. Shuvo installs, tests and reports.
- Stability comes before experimental features. Working parts are not broken for tuning.
- Every optimization needs a measurement before and after. Android's own numbers on this phone are the comparison (TEST_RESULTS.md).
- No temporary workarounds and no architecture changes without need.
- Nothing is flashed without Shuvo's explicit approval.
- Original firmware and recovery files stay unchanged.
- Android parts only provide hardware support. The system on top is Sailfish OS.
- Jolla's Android AppSupport is not available to community ports. Waydroid is the candidate.

Start each session with PROGRESS.md. Update all of these documents at the end.
Labels used: **Verified** (checked, with evidence), **Assumed**, **Reported** (someone else's claim).
