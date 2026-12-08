# `garnet-lang-bin` (Arch Linux / Omarchy `PKGBUILD` — Production `v0.8.5`)

Arch Linux / Omarchy binary package definition (`PKGBUILD` + `.SRCINFO`) for **Garnet lang** (`v0.8.5`, `https://garnet-lang.org`), supporting both **`x86_64`** and **`aarch64`** (including Omarchy `v4.5+` / `v4.6+` on Apple Silicon) against a `GLIBC_2.34` floor.

## Why `garnet-lang-bin` (and not `garnet` / `garnet-bin`)

Live AUR lookup (`https://aur.archlinux.org/rpc/v5/search/garnet`) confirms that `garnet` and `garnet-bin` are already owned by **Microsoft Research's Garnet cache-store** (`https://microsoft.github.io/garnet`).

- **Zero binary conflict:** Microsoft's `garnet-bin` installs `/usr/bin/GarnetServer`, never `/usr/bin/garnet`.
- **Clean namespace:** `garnet-lang-bin` installs `/usr/bin/garnet` and coexists cleanly with Microsoft Garnet and with the future side-by-side Nightly package (`garnet-lang-nightly-bin` -> `/usr/bin/garnet-nightly`).

## Install on Arch Linux / Omarchy Today (GitHub `PKGBUILD` Repository)

> **AUR Mirror Status:** Arch Linux's AUR (`aur.archlinux.org`) has temporarily paused new account registration (`HTTP 503` anti-bot mitigation; watch Arch Linux News / `aur-general`). This repository (`Island-Dev-Crew/garnet-lang-bin`) publishes the exact GPG-verified `PKGBUILD` + `.SRCINFO` today, and will be mirrored verbatim to `https://aur.archlinux.org/packages/garnet-lang-bin` as soon as AUR registration reopens.

Import the official Garnet release signing key once, then clone and build the package locally with `makepkg`:

```bash
curl --proto '=https' --tlsv1.2 -fsSL https://garnet-lang.org/garnet-release-keys.asc | gpg --import
git clone https://github.com/Island-Dev-Crew/garnet-lang-bin.git
cd garnet-lang-bin
makepkg -si
garnet --version
```

Once the AUR mirror goes live after Arch reopens registration, Omarchy users will also be able to install directly with:

```bash
omarchy pkg aur add garnet-lang-bin
# or directly with yay:
yay -S garnet-lang-bin
```

- **Pinned GPG Release Key (`validpgpkeys`):** `7431 F1BF AC2A 395D E897 5A3C 3DB8 CC71 3A6B CD50` (`Garnet Release Signing <hello@garnet-lang.org>`).
- **Direct Signed Release Tarballs:** You can also download `garnet-0.8.5-x86_64-unknown-linux-gnu.tar.gz` or `garnet-0.8.5-aarch64-unknown-linux-gnu.tar.gz` alongside `SHA256SUMS` and `SHA256SUMS.asc` directly from `https://github.com/Island-Dev-Crew/garnet/releases/tag/v0.8.5`.

## Verify Locally Before Publishing

```bash
bash verify-aur-package.sh
```

On an Arch / Omarchy build host, also run:

```bash
makepkg --printsrcinfo > .SRCINFO
namcap PKGBUILD
makepkg -s --verifysource
makepkg -s
namcap garnet-lang-bin-0.8.5-1-*.pkg.tar.zst
```

## Scope & Limits (`v0.8.5`)

- `garnet-lang-bin` packages the `garnet` CLI binary from the signed `v0.8.5` release tarballs (`bin/garnet`).
- `garnet-lsp` currently ships in the `v0.8.5` VS Code `.vsix` assets and is planned for inclusion in Linux release tarballs in `v0.8.6` (until then, see `../nvim-and-tui/README.md` for pinned-SHA source build instructions).
- Garnet `v0.8.5` is a research-grade release (`v0.x`); `garnet sandbox` generates policy profiles only (`enforced: false`).

Maintained by Island Development Crew (`hello@garnet-lang.org`). Dual-licensed under MIT OR Apache-2.0.
