# OpenDeck Auto-Restarter

A lightweight Linux automation tool that automatically restarts OpenDeck in the background (minimized) whenever you plug in your Streamdeck. 

This repository solves the common issue where OpenDeck stops responding after the Streamdeck is unplugged and reconnected. It escapes `udev`'s strict background-process killing by handing the execution over to your user's graphical session manager via `systemd-run`.

## Prerequisites
* Linux with `udev` and `systemd`
* [OpenDeck](https://github.com/vgonis/opendeck) installed at `/usr/bin/opendeck`

## Installation

The installer will automatically detect your currently logged-in user and extract the exact Vendor and Product IDs from your plugged-in Streamdeck.

1. **Plug in your Streamdeck** (the script needs it connected to read its USB IDs).
2. Clone this repository and navigate into it:
   ```bash
   git clone <your-repo-url>
   cd <your-repo-name>
   ```
3. Make the installer executable:
   ```bash
   chmod +x install.sh
   ```
4. Run the installer with `sudo`:
   ```bash
   sudo ./install.sh
   ```

## How it works

The repository contains template files that the `install.sh` script dynamically updates and moves into your system folders:

* **`99-streamdeck.rules`**: Installed to `/etc/udev/rules.d/`. Listens for your specific Streamdeck hardware IDs and triggers the bash script.
* **`restart_opendeck.sh`**: Installed to `/usr/local/bin/`. Kills the frozen OpenDeck instance and safely spawns a new, minimized instance (`--hide`) inside your active user session.

To test after installing, simply unplug and replug your Streamdeck!