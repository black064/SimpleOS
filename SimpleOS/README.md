# SimpleOS

Distribuição Linux baseada em Arch Linux, com KDE Plasma personalizado, instalador gráfico e ISO reproduzível via archiso.

**Estado atual: Etapa 1 (base).** Ainda sem identidade visual própria, apps Simple* nem instalador: o perfil gera uma ISO live com Plasma, firewall nftables, rede, áudio e pt-BR.

## Como compilar (em uma máquina Arch Linux)

```
sudo pacman -S --needed archiso grub base-devel git qemu-desktop edk2-ovmf
make check      # valida os scripts
make iso        # gera build/out/simpleos-AAAA.MM.DD-x86_64.iso (+ .sha256)
make vm         # testa em QEMU/UEFI
make vm-bios    # testa em QEMU/BIOS
```

Login no live: usuário `live`, senha `live` (a sessão entra sozinha, sem pedir).

## O que testar na Etapa 1
1. `make vm`: aparece o menu GRUB com "SimpleOS Live".
2. A sessão Plasma abre sozinha como usuário `live`, em português do Brasil, teclado ABNT2.
3. Rede funciona (NetworkManager). `sudo nft list ruleset` mostra a tabela `inet simpleos` (entrada bloqueada por padrão).
4. `make vm-bios` também inicializa (syslinux).

## Estrutura
Compilação sem Arch: veja `.github/workflows/build-iso.yml` (GitHub Actions).
Veja `documentation/DEPENDENCIES.md`. O perfil está em `iso/`; os scripts, em `scripts/`.
