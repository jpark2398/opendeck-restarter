#!/bin/bash

# Kill the existing process
pkill -x opendeck

# Give the OS a moment to release the USB device and ports
sleep 1

# The installer will replace this placeholder with the actual username
TARGET_USER="__TARGET_USER__"
USER_UID=$(id -u "$TARGET_USER")

# Hand the launch command over to the user's session manager so udev doesn't kill it.
# The --hide flag tells OpenDeck to start minimized to the system tray.
sudo -u "$TARGET_USER" XDG_RUNTIME_DIR=/run/user/"$USER_UID" systemd-run --user /usr/bin/opendeck --hide