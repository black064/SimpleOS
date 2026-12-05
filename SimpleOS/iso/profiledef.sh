#!/usr/bin/env bash
# shellcheck disable=SC2034
# Perfil archiso do SimpleOS (Etapa 1).
iso_name="simpleos"
iso_label="SIMPLEOS_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="SimpleOS Project"
iso_application="SimpleOS Live/Installer"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="arch"
buildmodes=('iso')
# UEFI via GRUB (conforme especificação) + BIOS Legacy via syslinux
bootmodes=('bios.syslinux' 'uefi.grub')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--long' '-19')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/etc/sudoers.d/10-simpleos-live"]="0:0:440"
  ["/home/live"]="1000:1000:750"
  ["/home/live/.config"]="1000:1000:750"
  ["/home/live/.config/kxkbrc"]="1000:1000:644"
  ["/usr/local/bin/simpleos-live-setup"]="0:0:755"
)
