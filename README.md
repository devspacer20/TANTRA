# TANTRA

Project container repository for **Tantra OS** — a modern, rolling-release
Linux distribution built on Arch Linux.

All Tantra OS code (the archiso profile, installer, and CI) lives in the
[`TANTRA-OS`](https://github.com/devspacer20/TANTRA-OS) submodule.
See its README for build and install instructions.

## Layout

```
TANTRA/
├── README.md     # this file — project overview
├── .gitmodules   # submodule definition
└── TANTRA-OS/    # Tantra OS repository (submodule) — all code and files
    ├── airootfs/ efiboot/ syslinux/
    ├── Makefile packages.x86_64 pacman.conf profiledef.sh
    └── .github/workflows/build.yml
```

## Clone

```bash
git clone --recurse-submodules https://github.com/devspacer20/TANTRA.git
cd TANTRA/TANTRA-OS
```

## Build the ISO

```bash
cd TANTRA-OS
sudo pacman -S --needed archiso
make check   # static validation — no root needed
make build   # produces out/tantra-<version>-x86_64.iso
```

## Updating the submodule pointer

After pushing changes inside `TANTRA-OS/`, bump the pointer here:

```bash
cd TANTRA-OS && git pull   # or work/commit/push there first
cd ..
git add TANTRA-OS
git commit -m "Bump TANTRA-OS submodule"
git push
```
