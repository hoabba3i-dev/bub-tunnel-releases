# Installation & updates

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/installation.md)

> Rust 1.0.0 documentation · current stable release

## Requirements

- Linux AMD64 or ARM64, glibc 2.28 or newer.
- Debian/Ubuntu-style package management and administrative privileges.
- Access to GitHub and the system package repositories; curl must be available to run the bootstrap command.

Installations were tested on Ubuntu 20.04 (AMD64 and QEMU ARM64) and Ubuntu 26.04 (AMD64). Startup on glibc 2.28 was verified for both architectures; this is not a full installation test for every distribution.

## Install, reinstall or update

Run as root:

```bash
curl -fsSL https://raw.githubusercontent.com/hoabba3i-dev/bub-tunnel-releases/main/install.sh | bash
```

The official main-branch installer selects the architecture, installs prerequisites, verifies signed release metadata and the archive, and invokes the authenticated Rust installation transaction. No separate Rust toolchain is required. After success it opens the Manager in an interactive terminal; otherwise run `bub` later.

Run the same command for a recognized, authenticated Rust installation to install the latest Rust release. Same-version reinstall was tested; updates between two different public Rust versions have not yet been tested. Back up important settings before maintenance; service restarts can occur.

## Migration and recovery

- The installer can back up recognized inactive remnants of an incomplete installation automatically. It does not remove arbitrary configurations or overwrite a running legacy product.
- Back up active tunnels, configuration and license information before moving from Go or manually deployed development builds. Use the supported Manager Uninstall or migration procedure before installing the public Rust generation; do not fabricate version metadata or bypass integrity checks.
- Use the Manager's Uninstall action when removal is intended.
- If installation stops, read the reported log path. Logs may be written to a private fallback directory if the standard log path is unsafe. Share only relevant errors with support; never share signing keys or credentials.

The [stable release](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/rust-v1.0.0) contains signed archives. Prefer the current main-branch installer over the original install.sh snapshot attached to the release.
