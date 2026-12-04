#!/usr/bin/env bash
# Testa a ISO mais recente em QEMU usando o utilitário oficial run_archiso.
# Uso: scripts/run-vm.sh [--bios]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v run_archiso >/dev/null || { echo "ERRO: instale archiso, qemu-desktop e edk2-ovmf" >&2; exit 1; }
ISO="$(ls -t "$ROOT"/build/out/simpleos-*.iso 2>/dev/null | head -n1 || true)"
[[ -n $ISO ]] || { echo "ERRO: nenhuma ISO em build/out. Rode 'make iso' primeiro." >&2; exit 1; }

if [[ ${1:-} == "--bios" ]]; then
  run_archiso -i "$ISO"
else
  run_archiso -u -i "$ISO"   # -u = UEFI (OVMF)
fi
