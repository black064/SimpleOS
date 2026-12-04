#!/usr/bin/env bash
# Compila os PKGBUILDs de packages/ e cria o repositório local em build/repo.
# Executar como usuário comum (makepkg recusa root).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO="$ROOT/build/repo"

shopt -s nullglob
pkgbuilds=("$ROOT"/packages/*/PKGBUILD)
if (( ${#pkgbuilds[@]} == 0 )); then
  echo "Nenhum PKGBUILD em packages/ ainda; nada a compilar."
  exit 0
fi
[[ $EUID -ne 0 ]] || { echo "ERRO: não execute como root" >&2; exit 1; }

mkdir -p "$REPO"
for p in "${pkgbuilds[@]}"; do
  echo ">> Compilando $(basename "$(dirname "$p")")"
  ( cd "$(dirname "$p")" && PKGDEST="$REPO" makepkg -sCf --noconfirm )
done
repo-add "$REPO/simpleos.db.tar.zst" "$REPO"/*.pkg.tar.zst
echo ">> Repositório pronto em $REPO"
