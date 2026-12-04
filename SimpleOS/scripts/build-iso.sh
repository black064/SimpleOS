#!/usr/bin/env bash
# Gera a ISO do SimpleOS. Deve ser executado como root em uma máquina Arch Linux.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
PROFILE="$BUILD/profile"
WORK="$BUILD/work"
OUT="$BUILD/out"
RELENG="/usr/share/archiso/configs/releng"

die() { echo "ERRO: $*" >&2; exit 1; }

[[ $EUID -eq 0 ]]                  || die "execute como root (ex.: sudo make iso)"
command -v mkarchiso >/dev/null    || die "pacote 'archiso' não instalado (pacman -S archiso)"
[[ -d $RELENG ]]                   || die "perfil releng não encontrado em $RELENG"
grep -q "'bios.syslinux'" "$RELENG/profiledef.sh" \
  || die "esta versão do archiso usa nomes de bootmodes diferentes. Compare $RELENG/profiledef.sh com iso/profiledef.sh e ajuste 'bootmodes'."

# Reprodutibilidade: usa a data do último commit, se existir.
if [[ -z ${SOURCE_DATE_EPOCH:-} ]]; then
  SOURCE_DATE_EPOCH="$(git -C "$ROOT" log -1 --format=%ct 2>/dev/null || date +%s)"
fi
export SOURCE_DATE_EPOCH

echo ">> Preparando perfil em $PROFILE"
rm -rf "$PROFILE" "$WORK"
mkdir -p "$PROFILE" "$OUT"

# Configurações de boot (GRUB/syslinux/efiboot) vêm do releng e são rebatizadas.
cp -r "$RELENG"/grub "$RELENG"/syslinux "$RELENG"/efiboot "$PROFILE"/
find "$PROFILE/grub" "$PROFILE/syslinux" "$PROFILE/efiboot" -type f \
     \( -name '*.cfg' -o -name '*.conf' \) \
     -exec sed -i -e 's/Arch Linux install medium/SimpleOS Live/g' -e 's/Arch Linux/SimpleOS/g' {} +

# Nosso perfil sobrepõe tudo.
cp -a "$ROOT/iso/." "$PROFILE/"
install -Dm644 "$ROOT/branding/os-release" "$PROFILE/airootfs/etc/os-release"

# Repositório local com os pacotes SimpleOS (se já foi construído com 'make repo').
if [[ -f $BUILD/repo/simpleos.db.tar.zst ]]; then
  echo ">> Usando repositório local $BUILD/repo"
  {
    echo
    echo "[simpleos]"
    echo "SigLevel = Optional TrustAll"
    echo "Server = file://$BUILD/repo"
  } >> "$PROFILE/pacman.conf"
fi

echo ">> Executando mkarchiso (isso pode levar vários minutos)"
mkarchiso -v -w "$WORK" -o "$OUT" "$PROFILE"

ISO="$(ls -t "$OUT"/simpleos-*.iso | head -n1)"
( cd "$OUT" && sha256sum "$(basename "$ISO")" > "$(basename "$ISO").sha256" )
echo ">> ISO gerada: $ISO"
