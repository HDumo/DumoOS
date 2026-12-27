**Test release.** Try it in a virtual machine before installing it on a PC you rely on.

For 64-bit Intel and AMD PCs (BIOS or UEFI). It does not run on ARM PCs or Apple Silicon Macs.

## 1. Download
Download every `DumoOS-26.04-amd64.iso.part*` file and `SHA256SUMS` into one folder.

## 2. Join the parts into the ISO

Windows (Command Prompt, in that folder):

```
copy /b DumoOS-26.04-amd64.iso.part00+DumoOS-26.04-amd64.iso.part01+DumoOS-26.04-amd64.iso.part02+DumoOS-26.04-amd64.iso.part03 DumoOS-26.04-amd64.iso
```

You need **every** part listed on this release, in order. If there are more or fewer than four,
change the command to match. An incomplete ISO does not start: VirtualBox reports that no
bootable device was found.

Linux:

```bash
cat DumoOS-26.04-amd64.iso.part* > DumoOS-26.04-amd64.iso
```

## 3. Check it
The result must match the first line of `SHA256SUMS`. On Windows:

```
certutil -hashfile DumoOS-26.04-amd64.iso SHA256
```

## 4. Install
Write the ISO to a USB stick of 16 GB or more with [balenaEtcher](https://etcher.balena.io) or
[Rufus](https://rufus.ie), boot the PC from it, and choose **Try or Install DumoOS**.
Back up your files first. In the installer, choose disk encryption.

The installer copies about 385,000 files. It can take well under an hour on a PC with an SSD,
and several hours in a slow virtual machine. Stop the computer from sleeping while it runs.

**If you have version 0.1.0:** its installer lets you continue with an empty password, so type
one of 10 characters or more. On a slow disk it can also end with "Could not unmount the root of
the target system" although the install is complete: restart without the ISO or USB stick.

### Trying it in VirtualBox
Choose type **Linux**, version **Ubuntu (64-bit)**. A 32-bit version will not start the ISO.
Give it 8 GB of memory (at least 4), a 60 GB disk and **Enable EFI**. If the VirtualBox window
shows a green turtle icon in the status bar, Windows Hyper-V is in use and the VM is much slower.

DumoOS is an unofficial remix of Kubuntu. It is not made or endorsed by Canonical or the
Kubuntu project.
