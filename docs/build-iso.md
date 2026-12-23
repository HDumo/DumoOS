# Build the DumoOS ISO with Cubic

These steps have **not been tried yet**. Correct this file as you go.

You need an Ubuntu or Kubuntu system (a virtual machine works), the Kubuntu 26.04 ISO and
about 30 GB of free space.

1. Install Cubic, following <https://github.com/PJ-Singh-001/Cubic>.
2. Start Cubic, choose an empty project folder and select the Kubuntu 26.04 ISO.
3. Early check: on your first try, change nothing, generate the ISO and confirm it boots in a
   virtual machine.
4. In Cubic's terminal, get this repository and run the installer:

   ```bash
   apt-get update && apt-get install -y git
   ```

   ```bash
   git clone https://github.com/HDumo/DumoOS.git /opt/dumoos
   ```

   ```bash
   /opt/dumoos/scripts/install.sh
   ```

   It should end with "image build: Flatpak apps and drivers will be installed on first boot".

5. Run `/opt/dumoos/tests/check.sh`. Apps show `WAIT`, and nothing should show `FAIL`.
6. Generate the ISO, then install it in a virtual machine.
7. Stay online after the first login. Apps and drivers download in the background. Follow
   progress with:

   ```bash
   journalctl -fu dumoos-first-boot
   ```
