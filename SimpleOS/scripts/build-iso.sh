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
command -v grub-install >/dev/null || die "pacote 'grub' não instalado (pacman -S grub); o archiso precisa dele para o boot UEFI"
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

# Links simbólicos são criados aqui (e não guardados no repositório) para que o projeto
# sobreviva a ZIP, Windows e upload pelo site do GitHub, que perdem links simbólicos.
AR="$PROFILE/airootfs"
SD="$AR/etc/systemd/system"
mkdir -p "$SD/multi-user.target.wants" "$SD/timers.target.wants"
ln -sf /usr/lib/systemd/system/sddm.service            "$SD/display-manager.service"
ln -sf /usr/lib/systemd/system/graphical.target        "$SD/default.target"
ln -sf /usr/lib/systemd/system/NetworkManager.service  "$SD/multi-user.target.wants/NetworkManager.service"
ln -sf /usr/lib/systemd/system/nftables.service        "$SD/multi-user.target.wants/nftables.service"
ln -sf /usr/lib/systemd/system/bluetooth.service       "$SD/multi-user.target.wants/bluetooth.service"
ln -sf /etc/systemd/system/simpleos-live-setup.service "$SD/multi-user.target.wants/simpleos-live-setup.service"
ln -sf /usr/lib/systemd/system/fstrim.timer            "$SD/timers.target.wants/fstrim.timer"
ln -sf /usr/share/zoneinfo/America/Sao_Paulo           "$AR/etc/localtime"
# Contas de usuário estáticas (mesmo padrão do perfil releng do archiso):
# root (senha vazia, só no live) e live (senha: live). Os usuários de sistema
# (sddm, dbus, polkitd...) são recriados no boot pelo systemd-sysusers.
command -v openssl >/dev/null || die "openssl não encontrado"
LIVE_HASH="$(openssl passwd -6 -salt simpleos live)"
{
  echo 'root:x:0:root'
  for g in wheel audio video storage optical network input render; do
    gid="$( (getent group "$g" || true) | cut -d: -f3)"
    [[ -n $gid ]] && echo "$g:x:$gid:live"
  done
  echo 'live:x:1000:'
} > "$AR/etc/group"
awk -F: '{printf "%s:!::%s\n", $1, $4}' "$AR/etc/group" > "$AR/etc/gshadow"
printf 'root:x:0:0:root:/root:/bin/bash\nlive:x:1000:1000:SimpleOS Live:/home/live:/bin/bash\n' > "$AR/etc/passwd"
printf 'root::20000::::::\nlive:%s:20000::::::\n' "$LIVE_HASH" > "$AR/etc/shadow"

# Corrige fins de linha CRLF (arquivos editados no Windows) e permissão de execução.
sed -i 's/\r$//' "$AR/usr/local/bin/simpleos-live-setup"
chmod +x "$AR/usr/local/bin/simpleos-live-setup"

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
