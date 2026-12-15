# TANTRA

Project container repository for **Tantra OS** and **Bholenath**.

| Component | Description |
|---|---|
| [TANTRA-OS](TANTRA-OS/) | Tantra OS — a modern, rolling-release Linux distribution built on Arch Linux. An archiso profile with a KDE Plasma live/installer image and the `tantra-install` guided installer. |
| [bholenath](bholenath/) | Bholenath — a terminal AI coding agent; a rebranded fork of [OpenCode](https://github.com/anomalyco/opencode). |

## Repository layout

```
TANTRA/
├── README.md      # this file — project overview
├── .gitmodules    # TANTRA-OS submodule definition
├── TANTRA-OS/     # Tantra OS repository (git submodule) — ISO profile, installer, CI
│   ├── airootfs/ efiboot/ syslinux/
│   ├── Makefile packages.x86_64 pacman.conf profiledef.sh
│   └── .github/workflows/build.yml
└── bholenath/     # Bholenath source tree (Bun monorepo) — CLI, TUI, server, SDKs
    ├── packages/ services/ sdks/
    ├── install package.json bunfig.toml
    └── README.md
```

`TANTRA-OS/` is tracked as a git submodule pointing at
[`devspacer20/TANTRA-OS`](https://github.com/devspacer20/TANTRA-OS).
`bholenath/` is tracked directly in this repository.

## Clone

```bash
git clone --recurse-submodules https://github.com/devspacer20/TANTRA.git
cd TANTRA
```

If you already cloned without `--recurse-submodules`:

```bash
git submodule update --init --recursive
```

## Tantra OS

Build and test the ISO from the `TANTRA-OS/` submodule (requires an
Arch-based host with `archiso` and root for the build):

```bash
cd TANTRA-OS
sudo pacman -S --needed archiso
make check   # static validation — no root needed
make build   # produces out/tantra-<version>-x86_64.iso
make run     # optional: boot in QEMU/KVM
```

Boot the ISO, connect to a network, and run `sudo tantra-install` to install.
See [TANTRA-OS/README.md](TANTRA-OS/README.md) for options, design defaults,
troubleshooting, and the roadmap.

### Updating the submodule pointer

After pushing changes inside `TANTRA-OS/`, bump the pointer here:

```bash
cd TANTRA-OS && git pull   # or work/commit/push there first
cd ..
git add TANTRA-OS
git commit -m "Bump TANTRA-OS submodule"
git push
```

## Bholenath

Bholenath is an open-source AI coding agent that runs in your terminal and
works with the model provider of your choice. It ships with free models through
the OpenCode provider and supports local models via Ollama.

```bash
bholenath                              # open the interactive TUI
bholenath run "Explain this repository"
bholenath models                       # list available models
bholenath --help
```

### Development

Requires [Bun](https://bun.sh) (see `packageManager` in `bholenath/package.json`).

```bash
cd bholenath
bun install
bun run dev                                             # run CLI/TUI from source
bun run --cwd packages/cli build --single --skip-web-ui # build local binary
```

The compiled binary is written to
`packages/cli/dist/cli-<platform>-<arch>/bin/bholenath`.

See [bholenath/README.md](bholenath/README.md) for configuration, model
providers, and offline usage. Bholenath is a fork of OpenCode and is not
affiliated with or endorsed by the OpenCode project; original copyright and
license notices are preserved in [bholenath/LICENSE](bholenath/LICENSE) and
[bholenath/NOTICE](bholenath/NOTICE).

## License

Tantra OS (the `TANTRA-OS/` submodule) is released under the MIT License; see
[TANTRA-OS/LICENSE](TANTRA-OS/LICENSE). Bholenath is released under the MIT
License; see [bholenath/LICENSE](bholenath/LICENSE). Built Tantra OS images
contain Arch Linux and third-party packages under their own licenses.
