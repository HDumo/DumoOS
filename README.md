# DumoOS

A Windows-like desktop built on Kubuntu 26.04 LTS. See [PLAN.md](PLAN.md) for the plan and
[docs/discussion.md](docs/discussion.md) for the discussion that started it.

![DumoOS desktop in the test environment](docs/images/desktop-test.png)

## Coming from Windows

| Windows 11 | DumoOS |
|---|---|
| Centred taskbar with Start, Search and Task View | Same |
| This PC and Recycle Bin on the desktop | Same |
| File Explorer, Settings, Control Panel, Task Manager | Same names |
| Notepad, Paint, Calculator, Snipping Tool, Photos | Same names |
| Camera, Clock, Voice Recorder, Media Player, Terminal | Same names |
| Microsoft Store | DumoOS Store |
| Win+E, Win+D, Win+L, Win+I, Win+V, Win+arrows, Alt+Tab | Same |
| Win+R (run), Win+S (search), Win+Shift+S, Ctrl+Shift+Esc | Same |
| Win+Tab (Task View) | Same; needs working 3D graphics |

Underneath it is Linux, so not every Windows program runs and games with some anti-cheat do not.
USB start-up still shows the Kubuntu logo for a moment.

## Get the ISO

The release workflow builds a ready-to-install ISO and attaches it to a GitHub release:

1. Open the repository's **Actions** tab and choose **Build ISO**.
2. Press **Run workflow**, enter a tag such as `v0.1.0`, and confirm.
3. When it finishes, open **Releases** and follow the instructions on the release.

The ISO is about 6.8 GB, larger than the 2 GiB GitHub allows per file, so the release holds
numbered parts that you join on your PC. It is for 64-bit Intel and AMD PCs (BIOS or UEFI), not
ARM PCs or Apple Silicon Macs. Apps are included, so installing needs no internet.

To build it on a Linux machine instead:

```bash
sudo ./scripts/build-iso.sh kubuntu-26.04.1-desktop-amd64.iso DumoOS-26.04-amd64.iso
```

A public release shares a modified Ubuntu. The installer is renamed, but Kubuntu and Ubuntu logos
and names remain in places, and
[Ubuntu's IP policy](https://ubuntu.com/legal/intellectual-property-policy) asks for those to be
removed from modified versions that are shared.

## Before installing

Two protections can only be chosen outside this script:

- **Encrypt the disk** in the installer. Without it, anyone holding the PC can read your files.
- **Turn on Secure Boot** in the PC's firmware settings.

## Install on top of Kubuntu

Instead of the ISO, you can add DumoOS to an existing Kubuntu.

Try it in a virtual machine first. On a fresh Kubuntu 26.04 install:

```bash
sudo apt-get install -y git
```

```bash
git clone https://github.com/HDumo/DumoOS.git
```

```bash
sudo ./DumoOS/scripts/install.sh
```

The install downloads a few GB. Restart afterwards. To restyle the account you already have
(this replaces its taskbar layout):

```bash
dumoos-apply-look
```

Check the result:

```bash
./DumoOS/tests/check.sh
```

## Options

Put these before the script, for example `sudo DUMO_LAYOUT=10 ./DumoOS/scripts/install.sh`.

| Option | Default | Meaning |
|---|---|---|
| `DUMO_LAYOUT` | `11` | `11` centres the taskbar, `10` puts it on the left |
| `DUMO_STEAM` | `1` | Install Steam |
| `DUMO_MSFONTS` | `0` | Install Microsoft core fonts. Setting `1` accepts Microsoft's licence |

## What you get

- Windows-style taskbar, double-click to open, and a DumoOS wallpaper
- A Control Panel on the taskbar, with Administrative Tools for administrators
- Right-click menus with Paste, Cut, Copy, Rename, Move to Trash and Delete
- Win+Shift+S for a region screenshot and Ctrl+Shift+Esc for the task manager
- `.exe` and `.msi` files open in Bottles
- Bottles, ONLYOFFICE, Steam, Timeshift, codecs and Office-compatible fonts

To change what gets installed, edit the lists in [packages/](packages/). To change the Control
Panel, edit the lists in [config/control-panel/](config/control-panel/).

![Control Panel in the test environment](docs/images/control-panel-test.png)

## Administrators and standard users

An administrator is a member of the `sudo` group. Set it in **Control Panel → User Accounts**.
Use a standard account every day and keep the administrator account for changes.

| Administrative Tools | Standard user | Administrator |
|---|---|---|
| Task Manager | yes | yes |
| Disk Management, Event Viewer, System Restore, Drivers, Software Sources | hidden and blocked | yes |
| Firewall | hidden from Control Panel; changes need an admin password | yes |

Changes to system-wide settings ask for an administrator password.

## Security

Applied on every install:

- Firewall on: all incoming connections refused
- Daily security updates for Ubuntu packages and Flatpak apps
- Screen locks after 10 minutes and after sleep, and sign-in always needs a password
- New passwords need at least 10 characters
- Home folders are private to their owner
- `sudo` asks again after 5 minutes
- Kernel and network hardening ([config/security/](config/security/))

What this costs you:

- The firewall blocks KDE Connect, file sharing from this PC and Steam streaming to other devices.
  To allow one, an administrator adds a rule in **Administrative Tools → Firewall**.
- Running Windows programs carries risk, including Windows malware. Bottles limits what they can
  reach, but only run programs you trust.

No setup makes a PC impossible to attack. Keep backups on a drive that is not always connected.

## What has been tested

Tested in Ubuntu 26.04 containers with the `kubuntu-desktop` package:

- The install, a second run of it, and `check.sh`
- Control Panel and Administrative Tools, as an administrator and as a standard user
- The desktop right-click menus
- The firewall turning on, password length rules, `sudo`, and private home folders
- A new user's first Plasma session: both taskbar styles, the wallpaper and the shortcuts
- The Bottles and ONLYOFFICE downloads

Not yet tested: a real PC or virtual machine, the Cubic ISO build, the first-boot timer under
systemd, graphics drivers, Steam, running a Windows program in Bottles, the screen lock, and
automatic updates.
