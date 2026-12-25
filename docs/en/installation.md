# Installation & updates

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/installation.md)

> Rust 1.0.0 documentation · public release pending

## Release status and requirements

Rust 1.0.0 is a signed release candidate, not yet a published stable release. The existing public installer still serves the previous Go edition. Do not use it to install Rust until the public release and installer switch are announced.

- Linux AMD64 or ARM64.
- glibc 2.39 or newer for the current candidate.
- Administrative privileges for installing and managing system services.
- Access to the official release repository.

Check your system before installing:

```bash
uname -m
getconf GNU_LIBC_VERSION
```

## After the Rust release is published

Use the official installation instructions on the [repository home page](../../README.md#installation). The installer selects the architecture and verifies the signed release. Open the Manager using `bub` after a successful installation.

## Updates and migration

The Rust Manager uses its own release channel. Do not treat an existing Go installation as a normal Rust update. Preserve a verified backup and follow the migration instructions published for the target release. Never install a package from an unofficial mirror that cannot pass the required integrity checks.
