# DumoOS

A Windows-like desktop built on Kubuntu 26.04 LTS. See [PLAN.md](PLAN.md) for the plan and
[docs/discussion.md](docs/discussion.md) for the discussion that started it.

![DumoOS desktop in the test environment](docs/images/desktop-test.png)

## Install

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

If `main` does not have the scripts yet, add `-b claude/zealous-hamilton-m2h27z` to the clone.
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
- Win+Shift+S for a region screenshot and Ctrl+Shift+Esc for the task manager
- `.exe` and `.msi` files open in Bottles
- Bottles, ONLYOFFICE, Steam, Timeshift, codecs and Office-compatible fonts

To change what gets installed, edit the lists in [packages/](packages/).

## What has been tested

Tested in Ubuntu 26.04 containers with the `kubuntu-desktop` package:

- The install, a second run of it, and `check.sh`
- A new user's first Plasma session: both taskbar styles, the wallpaper and the shortcuts
- The Bottles and ONLYOFFICE downloads

Not yet tested: a real PC or virtual machine, the Cubic ISO build, the first-boot timer under
systemd, graphics drivers, Steam, and running a Windows program in Bottles.
