#!/usr/bin/env python3
import sys
import subprocess
import os
import pathlib

# --- Configuration ---
MENU_COMMAND = "fuzzel -d"
PERSISTENT_FILE = os.path.join(
    os.environ.get("XDG_CONFIG_HOME", os.path.expanduser("~/.config")),
    "quickshell/bluetooth.lastdev",
)
# ---------------------


def get_bluetooth_devices():
    """Returns a list of tuples (mac, name) for all paired devices."""
    try:
        result = subprocess.run(
            ["bluetoothctl", "devices"], capture_output=True, text=True, check=True
        )
        devices = []
        for line in result.stdout.strip().split("\n"):
            parts = line.split(maxsplit=2)
            if len(parts) >= 3 and parts[0] == "Device":
                mac = parts[1]
                name = parts[2]
                devices.append((mac, name))
        return devices
    except (subprocess.CalledProcessError, FileNotFoundError):
        return []


def select_device():
    """Shows a menu to select a bluetooth device and saves the MAC."""
    devices = get_bluetooth_devices()
    if not devices:
        return

    menu_entries = []
    for mac, name in devices:
        menu_entries.append(f"{name} ({mac})")

    menu_input = "\n".join(menu_entries).encode("utf-8")

    try:
        process = subprocess.run(
            MENU_COMMAND.split(), input=menu_input, capture_output=True, check=True
        )
        selected_entry = process.stdout.decode("utf-8").strip()

        if selected_entry and "(" in selected_entry:
            mac = selected_entry.rsplit("(", 1)[1].strip(")")
            if len(mac.split(":")) == 6:
                try:
                    pathlib.Path(os.path.dirname(PERSISTENT_FILE)).mkdir(
                        parents=True, exist_ok=True
                    )
                    with open(PERSISTENT_FILE, "w") as pf:
                        pf.write(mac)

                    # Attempt to connect to the selected device
                    subprocess.run(["bluetoothctl", "connect", mac], check=False)
                except Exception:
                    pass

    except (subprocess.CalledProcessError, FileNotFoundError):
        pass


def main():
    # Status (connected device, battery) is read natively by the quickshell bar;
    # this script only provides the device picker.
    if len(sys.argv) > 1 and sys.argv[1] == "--select":
        select_device()
    else:
        print("usage: bluetooth.py --select", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
