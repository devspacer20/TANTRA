#!/usr/bin/env bash
#
# Tantra OS — airootfs customization.
# mkarchiso runs this script inside the live rootfs (chroot) after packages
# from packages.x86_64 have been installed into it.
#
set -euo pipefail

echo "==> Tantra OS: customize_airootfs.sh"

# --- Accounts ---------------------------------------------------------------
# /etc/passwd, /etc/group, /etc/shadow and /etc/gshadow in this profile only
# contain root and the live user "tantra". Create every system account and
# group shipped by the installed packages, then the runtime directories.
systemd-sysusers
systemd-tmpfiles --create

# The live user's supplementary groups (created by systemd-sysusers above).
for grp in wheel video audio input render storage; do
    if getent group "$grp" >/dev/null; then
        usermod -aG "$grp" tantra
    fi
done

# Create the live home dir and seed it from /etc/skel (useradd normally
# does this, but the live user is pre-seeded in /etc/passwd).
install -d -o tantra -g tantra -m 0755 /home/tantra
install -o tantra -g tantra -m 0644 /etc/skel/.bashrc /home/tantra/.bashrc

# --- Locale and time ---------------------------------------------------------
# en_IN.UTF-8, en_US.UTF-8 and hi_IN.UTF-8 are pre-uncommented in
# /etc/locale.gen in this profile; just generate them.
locale-gen
ln -sf /usr/share/zoneinfo/Asia/Kolkata /etc/localtime

# --- Services ----------------------------------------------------------------
systemctl enable \
    NetworkManager.service \
    bluetooth.service \
    systemd-timesyncd.service \
    avahi-daemon.service \
    cups.service \
    sddm.service

# PipeWire is a per-user service stack, enabled globally for new sessions.
systemctl --global enable \
    pipewire.service \
    pipewire-pulse.service \
    wireplumber.service

# --- Flatpak -----------------------------------------------------------------
# Add the Flathub remote so `flatpak install ...` works out of the box.
# Tolerate offline builds: users can re-run this command any time.
if command -v flatpak >/dev/null 2>&1; then
    timeout 60 flatpak remote-add --system --if-not-exists flathub \
        https://dl.flathub.org/repo/flathub.flatpakrepo \
        || echo "Warning: could not add the Flathub remote (offline build?). Add it later with: flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo"
fi

# --- Final tidy-up -----------------------------------------------------------
chmod 0755 /usr/local/bin/tantra-install

# Let each live boot generate its own machine-id.
rm -f /etc/machine-id

echo "==> Tantra OS: customize_airootfs.sh done"
