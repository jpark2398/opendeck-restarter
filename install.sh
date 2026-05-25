#!/bin/bash

# 1. Ensure the script is run with sudo privileges
if [ "$EUID" -ne 0 ]; then
  echo "Error: Please run this script with sudo."
  exit 1
fi

# Ensure we are running from the directory containing the script
cd "$(dirname "$0")"

# Check if the required template files exist in the directory
if [ ! -f "restart_opendeck.sh" ] || [ ! -f "99-streamdeck.rules" ]; then
    echo "Error: restart_opendeck.sh and 99-streamdeck.rules must be in the same folder as this installer."
    exit 1
fi

# 2. Determine the actual user (even when running as sudo)
TARGET_USER="${SUDO_USER:-$USER}"
if [ "$TARGET_USER" == "root" ]; then
  echo "Error: Could not determine the regular user. Please run via 'sudo ./install.sh'."
  exit 1
fi

echo "Installing OpenDeck udev automation for user: $TARGET_USER"

# 3. Dynamically find the Streamdeck USB IDs
echo "Scanning for Streamdeck..."
STREAMDECK_LINE=$(lsusb | grep -i -E "Stream Deck|Elgato" | head -n 1)

if [ -z "$STREAMDECK_LINE" ]; then
    echo "Error: No Streamdeck or Elgato device detected."
    echo "Please plug in the Streamdeck and run this script again."
    exit 1
fi

USB_ID=$(echo "$STREAMDECK_LINE" | awk '{print $6}')
VID=$(echo "$USB_ID" | cut -d: -f1)
PID=$(echo "$USB_ID" | cut -d: -f2)

echo "Found Streamdeck: Vendor ID [$VID] | Product ID [$PID]"

# 4. Install the restart script
echo "Installing /usr/local/bin/restart_opendeck.sh..."
cp restart_opendeck.sh /usr/local/bin/restart_opendeck.sh

# Inject the username into the live script
sed -i "s/__TARGET_USER__/$TARGET_USER/g" /usr/local/bin/restart_opendeck.sh
chmod +x /usr/local/bin/restart_opendeck.sh

# 5. Install the udev rule
echo "Installing udev rule at /etc/udev/rules.d/99-streamdeck.rules..."
cp 99-streamdeck.rules /etc/udev/rules.d/99-streamdeck.rules

# Inject the Vendor and Product IDs into the live rule
sed -i "s/__VID__/$VID/g" /etc/udev/rules.d/99-streamdeck.rules
sed -i "s/__PID__/$PID/g" /etc/udev/rules.d/99-streamdeck.rules

# 6. Reload udev rules to apply immediately
echo "Reloading udev rules..."
udevadm control --reload-rules
udevadm trigger

echo "Installation complete! Unplug and replug your Streamdeck to test."