# Dependências de build (máquina Arch Linux)

| Pacote | Para quê |
|---|---|
| grub | exigido pelo mkarchiso para o boot UEFI (`uefi.grub`) |
| archiso | `mkarchiso`, perfil releng, `run_archiso` |
| base-devel, git | compilar PKGBUILDs (`make repo`) |
| qemu-desktop, edk2-ovmf | testar a ISO em VM (`make vm`) |
| squashfs-tools, libisoburn, dosfstools, mtools | usados pelo mkarchiso (dependências do archiso) |
| shellcheck (opcional) | `make check` |

Requisitos: ~15 GB livres em disco, acesso à internet (mirrors do Arch), root para `mkarchiso`.

```
sudo pacman -S --needed archiso grub base-devel git qemu-desktop edk2-ovmf shellcheck
```

## Pendências conhecidas
- **Calamares não está nos repositórios oficiais do Arch** (está no AUR). A Etapa 4 criará um PKGBUILD em `packages/` e o repositório local o disponibilizará à ISO.
- **NVIDIA proprietário** não está na ISO: o `nvidia-utils` bloqueia o nouveau e deixaria GPUs antigas sem driver. A instalação será feita após detecção de hardware (instalador / Driver Manager).
