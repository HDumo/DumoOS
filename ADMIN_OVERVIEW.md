# DumoOS: admin overview

## What it is
A computer operating system setup that looks and works much like Windows. It is Kubuntu 26.04 (a version of Linux) plus scripts that restyle it, add programs and tighten security.

## Purpose and main goal
To let someone stop using Windows. The plan counts it as done when DumoOS has been the only daily system for 30 days, everything on the "must have" list works, and Windows has not been needed.

## What it does
- Windows-style taskbar, Start button, shortcuts and familiar program names.
- A Control Panel, with administrator-only tools hidden from standard users.
- Installs Bottles (to run many Windows programs), ONLYOFFICE, Steam, a backup/restore tool and codecs.
- Security on by default: firewall refusing incoming connections, daily updates, screen lock and password rules.
- Can be installed with a script on an existing Kubuntu system, or built into an installable disc image (ISO) from the Actions tab.

## Who manages what
An administrator (a member of the `sudo` group) can change system settings. Everyday use should be from a standard account.

## Limits
- It is Linux underneath: not every Windows program or game will run.
- Kubuntu 26.04 gets updates until April 2029, so plan an upgrade in 2028.
- The README says it has been tested in containers, not yet on a real PC or virtual machine.

## Where to look
`README.md` (install, options, security), `PLAN.md` (goals and phases), `scripts/` (what the install does), `packages/` (programs added and removed), `config/` (settings), `tests/check.sh` (checks an install).
