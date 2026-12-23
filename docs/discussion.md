# Original discussion

The discussion that started DumoOS. The Google redirect links have been removed.
[PLAN.md](../PLAN.md) corrects some points, such as how long Kubuntu is supported.

## Ways to build your own OS

You can take the Linux kernel and build your own Linux distribution. The kernel is open source
under the GPLv2, so anyone can download, modify and redistribute it alongside other software.
How you go about it depends on how much control you want versus how much time you want to
spend maintaining it.

1. **Build completely from scratch (hardest, most control).** You compile the kernel, core
   utilities (such as GNU Coreutils), a C library (`glibc` or `musl`), a bootloader (such as
   GRUB) and an init system (such as `systemd` or `OpenRC`) yourself. Best resource: the Linux
   From Scratch book. Best for deep learning, embedded devices or ultra-minimal systems.
2. **Use a build framework (embedded or custom appliances).** Tools such as the Yocto Project
   and Buildroot take a configuration file and output a bootable image. Best for IoT devices,
   routers, kiosks or single-purpose machines.
3. **Remaster or fork an existing distro (easiest, most practical).** Linux Mint, Pop!_OS and
   EndeavourOS are based on Ubuntu, Debian or Arch, with their own desktop and packages.
   Popular tools: Debian Live Build, Archiso, and Cubic (a GUI tool for customizing Ubuntu
   ISOs). Best for a daily-driver desktop, a rescue disk or a pre-configured environment.

**Licensing note:** if you distribute a distro publicly, any changes you make to the kernel
must have their source code available to everyone who receives it.

## The goal

> My main goal is to make an OS that is similar to Windows (I know about Ubuntu), and make
> sure I no longer use Windows.

## Recommendation

Build on top of Ubuntu LTS with a remastering tool such as Cubic, using the KDE Plasma desktop.
Building a desktop OS from scratch takes months of maintenance just to keep web browsers and
graphics drivers working. An Ubuntu base gives hardware support, security updates and software
compatibility, while still letting you change the look and the pre-installed apps.

## Components

- **Base:** the latest Ubuntu LTS (24.04 or 26.04).
- **Desktop:** KDE Plasma, which has a bottom taskbar, a Start-style menu, a system tray and
  window snapping.
- **Windows app support:** Wine and Bottles, to run `.exe` installers and programs.
- **PC gaming:** Steam with Proton.
- **Office:** LibreOffice, or ONLYOFFICE for an interface and file compatibility closer to
  Microsoft Office.

## Building the ISO with Cubic

1. Download a standard Ubuntu ISO, or a Kubuntu ISO, which already includes KDE Plasma.
2. Run Cubic on an existing Ubuntu installation or in a virtual machine such as VirtualBox.
3. In Cubic's terminal, remove unwanted apps, install KDE Plasma, add Windows-style themes and
   icons, and pre-install Bottles, Steam and ONLYOFFICE.
4. Generate the `.iso`, test it in VirtualBox, then flash it to a USB drive.

## Trade-offs

- **Unsupported software:** Adobe Creative Cloud and the Microsoft 365 desktop apps do not run
  natively on Linux. Use web versions or alternatives such as GIMP, Kdenlive or DaVinci Resolve.
- **Anti-cheat:** most single-player Windows games work with Proton, but competitive games with
  kernel-level anti-cheat (such as Valorant, Fortnite or Call of Duty) block Linux.
- **Dual-boot first:** install alongside Windows instead of deleting it on day one.
