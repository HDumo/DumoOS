# DumoOS plan

## Goal

A desktop OS that looks and works much like Windows, so that Windows can be removed from your PC.

**Done when:** DumoOS has been your only daily system for 30 days, everything on your
"must have" list works, and you have not needed to boot Windows.

## Decisions

| Area | Choice | Why |
|---|---|---|
| Base | Kubuntu 26.04 LTS | Ubuntu hardware and software support, with KDE Plasma 6.6 already set up |
| How to customize | Scripts kept in this repository | Repeatable, reviewable, and easy to redo after a mistake or a new release |
| ISO tool | Cubic, running the same scripts | Matches your original idea without hand-done steps that get lost |
| Windows programs | Wine through Bottles, Steam with Proton | Covers many programs and games, but not all |
| Kernel | The stock Ubuntu kernel | Gets security updates and works with Secure Boot |

Changes from the original discussion:

- **Support is three years, not five.** Kubuntu 26.04 gets updates until April 2029. Plan a move to the next LTS in 2028.
- **Wayland only.** Kubuntu 26.04 does not support the older X11 session. Check that your graphics card, screen sharing and remote desktop tools work before relying on it.
- **Script first, ISO second.** You can run the scripts on a normal Kubuntu install and use it daily before any ISO exists.

## Phase 0: Find out what you need (you)

This decides whether the plan can work, so do it before building anything.

- [ ] List every program you use in Windows, marked "must have" or "nice to have"
- [ ] List your games, and check each on [ProtonDB](https://www.protondb.com) and [Are We Anti-Cheat Yet](https://areweanticheatyet.com)
- [ ] For other programs, check [WineHQ AppDB](https://appdb.winehq.org) or find a Linux or web replacement
- [ ] List hardware: PC model, graphics card, Wi-Fi, printer, scanner, webcam, audio gear, anything with its own Windows app
- [ ] Note where your files live (local, OneDrive, Dropbox), and your browser, email and passwords

| Windows program | Must have? | Plan (native / web / Wine / replacement / none) | Tested? |
|---|---|---|---|
| | | | |

**Done when:** every "must have" has a plan other than "none". If one does not, decide
whether to give it up, keep a second Windows PC, or run Windows in a virtual machine
(which still means using and licensing Windows).

## Phase 1: Try it without risk (you)

- [ ] Install Kubuntu 26.04 in a virtual machine (VirtualBox)
- [ ] Boot a Kubuntu live USB on the real PC and test Wi-Fi, sound, display scaling, sleep, printer and webcam
- [ ] Write down anything that does not work

**Done when:** the hardware works, or you know the fix for each problem.

## Phase 2: Setup scripts (Claude writes, you test)

```text
scripts/
  install.sh        runs everything below, safe to run twice
  10-packages.sh    add and remove packages, including Steam
  20-apps.sh        open Windows programs with Bottles
  30-desktop.sh     look and behaviour defaults
  first-boot.sh     Flatpak apps (Bottles, ONLYOFFICE) and drivers
packages/           lists of what to install and remove
config/             Plasma settings applied to new users
tests/check.sh      reports whether each item installed correctly
```

- [x] Write the scripts and `check.sh`
- [ ] Decide what to remove and add, based on the Phase 0 list
- [x] Include drivers and media codecs
- [ ] Run on a fresh Kubuntu virtual machine

**Done when:** one command on a fresh install gives a working DumoOS and `check.sh` passes.

## Phase 3: Make it feel like Windows (Claude writes, you judge)

- [x] Taskbar with a centred or left Start button (your choice), pinned apps, clock and tray
- [ ] Start menu layout
- [ ] Shortcuts: Win+E, Win+D, Win+L, Win+V, Win+Shift+S, Ctrl+Shift+Esc, Alt+Tab
- [ ] Window snapping and title bar buttons
- [ ] File manager (Dolphin): double-click to open, familiar folders and drive list
- [x] Theme, icons, fonts and DumoOS wallpaper (our own or openly licensed, not Microsoft's)
- [x] `.exe` and `.msi` files open in Bottles on double-click

**Done when:** you can do your usual daily tasks without looking up how.

## Added after the first plan

- [x] Control Panel with all system settings, and admin-only Administrative Tools
- [x] Right-click Paste, Cut, Copy, Rename and Delete
- [x] Security first: firewall, automatic updates, screen lock, password and permission rules
- [ ] Encrypt the disk and turn on Secure Boot when installing on the real PC (you)
- [ ] Create a standard account for daily use (you)

## Phase 4: Windows programs and files (you, with help)

- [ ] Install and test each "must have" program, and record the result in the Phase 0 table
- [ ] Turn on Proton in Steam if needed, and test your games
- [ ] Open your real Word, Excel and PowerPoint files in ONLYOFFICE and check the layout
- [ ] Set up cloud sync, email, browser data and password manager

**Done when:** every "must have" passes in the virtual machine or on the real PC.
Games and graphics-heavy programs must be tested on the real PC.

## Phase 5: Build the ISO (Claude writes the steps, you run Cubic)

- [ ] Run Cubic on an Ubuntu or Kubuntu system, with the Kubuntu 26.04 ISO as input
- [ ] Copy this repository into Cubic's terminal and run `install.sh`
- [ ] Move anything that fails there (likely Flatpak apps) to `first-boot.sh`
- [ ] Generate the ISO, then boot and install it in a virtual machine
- [ ] Run `check.sh` on the installed system
- [x] Build script and release workflow, see [docs/build-iso.md](docs/build-iso.md)

Risk: Cubic has open reports of problems with some Ubuntu-based ISOs, and I found nothing
either way about Kubuntu 26.04. Try an unchanged build early. If it fails, keep using the
scripts on a normal install and look at Debian Live Build or another ISO method.

**Done when:** the ISO installs cleanly and needs no manual setup apart from signing in to accounts.

## Phase 6: Install next to Windows (you)

Read this whole list before starting. Partitioning mistakes can destroy data.

- [ ] Back up all files to an external drive, and open a few from the backup to check them
- [ ] Make a full disk image of Windows, and Windows recovery media
- [ ] Save your BitLocker recovery key somewhere off this PC
- [ ] Turn off Fast Startup in Windows
- [ ] Shrink the Windows partition from Windows Disk Management
- [ ] Install DumoOS in the free space and check that both systems boot
- [ ] Use DumoOS as your main system, and note each time you boot Windows and why

**Done when:** 30 days in a row without booting Windows.

## Phase 7: Remove Windows (you)

- [ ] Take a fresh backup
- [ ] Copy anything left on the Windows partition
- [ ] Remove the Windows partition and grow the DumoOS one (from a live USB)

This cannot be undone without the disk image from Phase 6.

## Keeping it running

- Install updates weekly, and set up system snapshots (Timeshift) and file backups.
- Changes to your setup go into the scripts, so a reinstall gives the same system.
- In 2028, test the scripts on the next Kubuntu LTS.

## Out of scope

- Building from Linux From Scratch or a custom kernel
- Publishing DumoOS to other people. If you want that later, check Ubuntu's trademark
  policy and the licence of every bundled app, theme and icon first.

## What I need from you

1. Your program and game list (Phase 0)
2. Your PC model and graphics card
3. Whether the look should follow Windows 10 or Windows 11

The first version of the scripts is written with defaults (Windows 11 style). See the [README](README.md)
for what has and has not been tested.

## Sources

- [Kubuntu 26.04 LTS release notes](https://kubuntu.org/news/kubuntu-26-04-release-notes/)
- [Cubic issue tracker](https://github.com/PJ-Singh-001/Cubic/issues)
