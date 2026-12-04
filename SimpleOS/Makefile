.RECIPEPREFIX = >
.PHONY: help check repo iso vm vm-bios clean

help:
> @echo "make check    - valida a sintaxe dos scripts"
> @echo "make repo     - compila PKGBUILDs de packages/ (como usuário comum)"
> @echo "make iso      - gera a ISO (precisa de root; usa sudo)"
> @echo "make vm       - testa a ISO no QEMU em modo UEFI"
> @echo "make vm-bios  - testa a ISO no QEMU em modo BIOS"
> @echo "make clean    - remove build/work, build/profile e build/out"

check:
> @for f in scripts/*.sh iso/profiledef.sh iso/airootfs/usr/local/bin/simpleos-live-setup; do bash -n $$f && echo "ok  $$f" || exit 1; done
> @if command -v shellcheck >/dev/null; then shellcheck scripts/*.sh iso/airootfs/usr/local/bin/simpleos-live-setup; fi

repo:
> scripts/build-repo.sh

iso:
> sudo scripts/build-iso.sh

vm:
> scripts/run-vm.sh

vm-bios:
> scripts/run-vm.sh --bios

clean:
> sudo rm -rf build/work build/profile build/out
