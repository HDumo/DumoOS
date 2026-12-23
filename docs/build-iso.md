# Build the DumoOS ISO

[scripts/build-iso.sh](../scripts/build-iso.sh) remasters the official Kubuntu 26.04.1 ISO. It
replaces the Cubic steps in the first plan, so a build needs no clicking and can run in GitHub
Actions ([build-iso.yml](../.github/workflows/build-iso.yml)).

You need Ubuntu 24.04 or later, about 35 GB free, internet, `xorriso` and `squashfs-tools`.

```bash
sudo ./scripts/build-iso.sh kubuntu-26.04.1-desktop-amd64.iso DumoOS-26.04-amd64.iso
```

It unpacks the Kubuntu system, runs `install.sh` inside it, adds the Flatpak apps, sets the
installer's name and password rule, and writes a new ISO that keeps the original BIOS, UEFI and
Secure Boot setup.

The image is not fully upgraded during the build. Security updates arrive after installation,
through automatic updates.
