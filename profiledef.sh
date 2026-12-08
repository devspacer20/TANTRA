#!/usr/bin/env bash
# Tantra OS — archiso profile definition.
# See https://wiki.archlinux.org/title/Archiso and `man mkarchiso`.
# shellcheck disable=SC2034

iso_name="tantra"
iso_label="TANTRA_$(date +%Y%m)"
iso_publisher="Tantra OS <https://github.com/devspacer20/TANTRA>"
iso_application="Tantra OS Live/installer"
iso_version="$(date +%Y.%m.%d)"
install_dir="tantra"

buildmodes=('iso')
bootmodes=(
  'bios.syslinux.mbr'
  'bios.syslinux.eltorito'
  'uefi-x64.systemd-boot.esp'
  'uefi-x64.systemd-boot.eltorito'
)

arch="x86_64"
pacman_conf="pacman.conf"

# Squashfs the airootfs (same compression options as the Arch releng profile).
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')

file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/root/customize_airootfs.sh"]="0:0:755"
  ["/usr/local/bin/tantra-install"]="0:0:755"
)
