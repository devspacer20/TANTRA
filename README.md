<div align="center">

<img src="airootfs/usr/share/pixmaps/tantra-logo.svg" width="120" alt="Tantra OS logo">

# Tantra OS

**Woven from Arch Linux.**

A modern, rolling-release Linux distribution built on Arch Linux — a thoughtfully
configured KDE Plasma live/installer image with a guided installer, PipeWire
audio, Btrfs subvolumes, and a developer-friendly base, ready on first boot.

</div>

> **Status: v0.1 foundation.** This repository contains the complete archiso
> profile to build a bootable Tantra OS ISO (UEFI + BIOS live media), the
> `tantra-install` guided installer, and CI that builds the ISO on every push.
> See the [roadmap](#roadmap) for what comes next.

---

## Highlights

- **Arch-based, rolling** — installs from current Arch `core`/`extra`/`multilib` repositories; update with `sudo pacman -Syu`.
- **Bootable live/installer ISO** — one image boots via UEFI (systemd-boot) or legacy BIOS (syslinux), on USB or VM. Tested boot entries include a `nomodeset` fallback.
- **KDE Plasma desktop** with SDDM auto-login into the live session, network/Bluetooth audio/tray integration, and bundled everyday apps (Firefox, Dolphin, Kate, Okular, mpv…).
- **Guided installer** (`tantra-install`) — UEFI/GPT partitioning, Btrfs subvolumes (`@`, `@home`, `@log`, `@cache`) or ext4, user creation, systemd-boot installs, and a `--dry-run` mode that prints every command before you commit.
- **Modern defaults** — PipeWire audio stack, NetworkManager, `reflector` mirror ranking, Flathub remote pre-configured, `base-devel` + git + neovim for development, Indic-script fonts included.

## Quick start

### Build the ISO

Requirements: an Arch-based host with `archiso`, `git`, and several GB of free disk + network access. Building needs root, so the Makefile calls `sudo`.

```bash
git clone https://github.com/devspacer20/TANTRA.git
cd TANTRA
sudo pacman -S --needed archiso
make check   # static validation (syntax, profile sanity) — no root needed
make build   # produces out/tantra-<version>-x86_64.iso
```

CI also builds the ISO on every push to `main` — download it from the
**Actions** tab artifacts if you don't want to build locally.

### Try it in a VM

```bash
make run     # QEMU/KVM, 4 GiB RAM, 32 GiB test disk, ISO attached
```

### Install it

1. Boot the ISO (the live desktop logs in automatically as user `tantra`;
   passwordless `sudo` is enabled **only** in the live session).
2. Connect to a network (tray icon or `nmcli`) — needed to download packages.
3. Run:

   ```bash
   sudo tantra-install
   ```

Options: `--disk /dev/nvme0n1`, `--fs ext4` (default `btrfs`), `--user NAME`,
`--hostname NAME`, `--timezone ZONE`, and `--dry-run` to preview.

> ⚠️ **The installer erases the selected disk.** Back up anything you care
> about first. Minimum disk size is 16 GiB (32 GiB recommended). UEFI boot
> is required for installed systems in v1; the live ISO also boots legacy BIOS.

### After installing

```bash
sudo pacman -Syu                                   # stay rolling
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
```

## Repository layout

```
.
├── profiledef.sh                  # archiso profile (image name, boot modes, squashfs)
├── packages.x86_64                # packages in the live/installer image
├── pacman.conf                    # repos used to build the image
├── airootfs/                      # overlay copied over the live rootfs
│   ├── root/customize_airootfs.sh # runs in the image chroot: accounts, locale, services
│   ├── usr/local/bin/tantra-install
│   ├── usr/share/tantra/          # packages.target + live-session README
│   └── etc/                       # os-release, passwd/group, locale, sddm, mkinitcpio…
├── efiboot/                       # systemd-boot entries for UEFI live boot
├── syslinux/                      # syslinux entries for BIOS live boot
├── Makefile                       # make build / check / run / clean
└── .github/workflows/build.yml    # CI: shellcheck + ISO build on every push
```

Two package lists exist on purpose: `packages.x86_64` builds the live image
superset (rescue/installer tools included), while
`airootfs/usr/share/tantra/packages.target` is what `tantra-install`
pacstraps onto the disk. **Keep them in sync when adding packages.**

## Design decisions (v1 defaults — all changeable)

| Area | Choice |
|---|---|
| Base | Arch Linux, x86_64, rolling |
| Kernel | `linux` (+ microcode images on the boot media) |
| Desktop | KDE Plasma (Wayland) + SDDM |
| Audio | PipeWire + WirePlumber |
| Networking | NetworkManager (+ ModemManager) |
| Installed bootloader | systemd-boot, GPT/UEFI |
| Filesystem | Btrfs subvolumes `@ @home @log @cache` (or ext4) |
| Live user | `tantra`, auto-login, locked root, passwordless sudo (live only) |
| Locale / timezone | `en_IN.UTF-8` (+ `en_US`, `hi_IN`) / `Asia/Kolkata` |

These are deliberately boring, well-supported choices for a first release.
To change the timezone, edit `airootfs/root/customize_airootfs.sh`; to
change the desktop or package set, edit `packages.x86_64` +
`packages.target` together.

## Roadmap

- [ ] Signed Tantra package repository (`[tantra]` in pacman.conf) with our own settings/branding packages
- [ ] Plymouth boot splash and default KDE wallpaper wired into the live session
- [ ] GUI installer evaluation (Calamares) alongside `tantra-install`
- [ ] NVIDIA proprietary driver image (`nvidia-open-dkms`) for gaming/hardware coverage
- [ ] Btrfs snapshots (Snapper/SnailSnap integration) and LUKS install option
- [ ] Secure Boot support (signed shim/systemd-boot)
- [ ] BIOS/CSM installed-system support and a non-KDE (Hyprland) flavour
- [ ] Release signing + checksums published per release

## Troubleshooting

- **Black screen in a VM** — pick the *(fallback)* boot entry (`nomodeset`), or disable 3D acceleration in the VM settings.
- **`tantra-install` says a disk is too small** — use at least 16 GiB (32 GiB recommended).
- **Secure Boot blocks the installed system** — disable Secure Boot in firmware for now; signed boot is on the roadmap. The live ISO itself boots with Secure Boot off.
- **Wi-Fi missing after install** — connect via NetworkManager tray; firmware is included (`linux-firmware`). For Broadcom `wl`, see the Arch wiki (`broadcom-wl-dkms`) once installed.
- **Build fails with permission errors** — rerun `make clean && make build` (the `work/` directory is root-owned; `make clean` uses sudo).

## Contributing

PRs welcome. Before opening one: run `make check`, and if you touched
packages, update both package lists. Keep scripts shellcheck-clean
(CI enforces this).

## License

The Tantra OS profile, scripts, and artwork in this repository are
released under the MIT License (see [LICENSE](LICENSE)). The built ISO
contains Arch Linux and third-party packages under their own licenses
(the kernel is GPL-2.0, for example); see `/usr/share/licenses/` in the
live image. Tantra OS is an independent project built on Arch Linux —
Arch Linux is a registered trademark of its respective owners.
